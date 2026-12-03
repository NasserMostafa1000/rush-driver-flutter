import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/driver_order.dart';
import '../../../earnings/presentation/providers/driver_earnings_providers.dart';
import 'driver_orders_list_providers.dart';
import 'driver_orders_providers.dart';

enum TripStep {
  offer,
  toPickup,
  confirmPickup,
  toDropoff,
  uploadProof,
  confirmOtp,
  complete,
}

class OrderTripState {
  const OrderTripState({
    required this.order,
    this.step = TripStep.offer,
    this.dropoffIndex = 0,
    this.proofPath,
    this.busy = false,
    this.error,
    this.checklist = const {},
  });

  final DriverOrder order;
  final TripStep step;
  final int dropoffIndex;
  final String? proofPath;
  final bool busy;
  final String? error;
  final Set<int> checklist;

  DriverOrderStop get currentDropoff =>
      order.details[dropoffIndex.clamp(0, order.details.length - 1)];

  bool get isLastDropoff => dropoffIndex >= order.details.length - 1;

  OrderTripState copyWith({
    DriverOrder? order,
    TripStep? step,
    int? dropoffIndex,
    String? proofPath,
    bool? busy,
    String? error,
    Set<int>? checklist,
    bool clearProof = false,
    bool clearError = false,
  }) {
    return OrderTripState(
      order: order ?? this.order,
      step: step ?? this.step,
      dropoffIndex: dropoffIndex ?? this.dropoffIndex,
      proofPath: clearProof ? null : (proofPath ?? this.proofPath),
      busy: busy ?? this.busy,
      error: clearError ? null : (error ?? this.error),
      checklist: checklist ?? this.checklist,
    );
  }
}

class OrderTripController extends StateNotifier<OrderTripState?> {
  OrderTripController(this._ref, this.orderId, this.fromOffer) : super(null) {
    _load();
  }

  final Ref _ref;
  final String orderId;
  final bool fromOffer;

  Future<void> _load() async {
    final home = _ref.read(homeOrdersProvider);
    DriverOrder? order = home.active?.id == orderId
        ? home.active
        : (home.offer?.id == orderId ? home.offer : null);
    if (order == null) {
      await _ref.read(homeOrdersProvider.notifier).refresh();
      final again = _ref.read(homeOrdersProvider);
      order = again.active?.id == orderId
          ? again.active
          : (again.offer?.id == orderId ? again.offer : null);
    }
    if (order == null) return;
    final start = fromOffer || order.isOffer
        ? TripStep.offer
        : (order.status == 'picked_up'
            ? TripStep.toDropoff
            : TripStep.toPickup);
    state = OrderTripState(order: order, step: start);
  }

  void toggleCheck(int i) {
    final s = state;
    if (s == null) return;
    final next = {...s.checklist};
    if (!next.add(i)) next.remove(i);
    state = s.copyWith(checklist: next);
  }

  Future<String?> accept() async {
    final s = state;
    if (s == null) return 'Order missing';
    state = s.copyWith(busy: true, clearError: true);
    final err = await _ref.read(homeOrdersProvider.notifier).accept(s.order.id);
    if (err != null) {
      state = state?.copyWith(busy: false, error: err);
      return err;
    }
    final active = _ref.read(homeOrdersProvider).active ?? s.order;
    state = OrderTripState(order: active, step: TripStep.toPickup);
    return null;
  }

  Future<String?> reject() async {
    final s = state;
    if (s == null) return 'Order missing';
    return _ref.read(homeOrdersProvider.notifier).reject(s.order.id);
  }

  void arrivedPickup() {
    final s = state;
    if (s == null) return;
    state = s.copyWith(step: TripStep.confirmPickup, checklist: {});
  }

  Future<String?> continueToDelivery() async {
    final s = state;
    if (s == null) return 'Order missing';
    if (s.checklist.length < 3) {
      return 'Complete the pickup checklist first.';
    }
    state = s.copyWith(busy: true, clearError: true);
    final result = await _ref
        .read(driverOrdersRepositoryProvider)
        .markPickedUp(s.order.id);
    return result.fold(
      (f) {
        state = state?.copyWith(busy: false, error: f.message);
        return f.message;
      },
      (order) {
        state = OrderTripState(
          order: order,
          step: TripStep.toDropoff,
          dropoffIndex: 0,
        );
        _ref.read(homeOrdersProvider.notifier).refresh();
        return null;
      },
    );
  }

  void arrivedDropoff() {
    final s = state;
    if (s == null) return;
    state = s.copyWith(step: TripStep.uploadProof, clearProof: true);
  }

  Future<void> pickProof({required bool camera}) async {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (file == null || state == null) return;
    state = state!.copyWith(proofPath: file.path);
  }

  void clearProof() => state = state?.copyWith(clearProof: true);

  void goConfirmOtp() {
    final s = state;
    if (s == null || s.proofPath == null) return;
    state = s.copyWith(step: TripStep.confirmOtp);
  }

  Future<String?> confirmDelivery(String code) async {
    final s = state;
    if (s == null) return 'Order missing';
    if (code.length != 6 || int.tryParse(code) == null) {
      return 'Enter the 6-digit delivery code.';
    }

    // Multi-drop: advance to next dropoff without closing the order.
    if (!s.isLastDropoff) {
      state = s.copyWith(
        step: TripStep.toDropoff,
        dropoffIndex: s.dropoffIndex + 1,
        clearProof: true,
      );
      return null;
    }

    state = s.copyWith(busy: true, clearError: true);
    final result =
        await _ref.read(driverOrdersRepositoryProvider).markDelivered(
              orderId: s.order.id,
              proofPath: s.proofPath,
            );
    return result.fold(
      (f) {
        state = state?.copyWith(busy: false, error: f.message);
        return f.message;
      },
      (order) {
        state = OrderTripState(order: order, step: TripStep.complete);
        invalidateDriverOrdersLists(_ref);
        invalidateDriverEarnings(_ref);
        _ref.read(homeOrdersProvider.notifier).refresh();
        return null;
      },
    );
  }
}

final orderTripProvider = StateNotifierProvider.autoDispose.family<
    OrderTripController, OrderTripState?, ({String orderId, bool fromOffer})>(
  (ref, arg) => OrderTripController(ref, arg.orderId, arg.fromOffer),
);

bool proofFileExists(String? path) =>
    path != null && File(path).existsSync();

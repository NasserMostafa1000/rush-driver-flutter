import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/localization/api_messages.dart';
import '../../../../core/localization/tr.dart';
import '../../../earnings/presentation/providers/driver_earnings_providers.dart';
import '../../data/delivery_code_service.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/entities/trip_stop.dart';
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
    this.proofPath,
    this.busy = false,
    this.error,
    this.checklist = const {},
    this.codeSent = false,
  });

  final DriverOrder order;
  final TripStep step;
  final String? proofPath;
  final bool busy;
  final String? error;
  final Set<int> checklist;

  /// The SMS code reached Firebase for the current drop-off.
  final bool codeSent;

  /// The place the driver is heading to (the last one once all are done).
  TripStop get stop => order.nextStop ?? order.stops.last;

  bool get isLastStop => order.stops.where((s) => !s.done).length <= 1;

  OrderTripState copyWith({
    DriverOrder? order,
    TripStep? step,
    String? proofPath,
    bool? busy,
    String? error,
    Set<int>? checklist,
    bool? codeSent,
    bool clearProof = false,
    bool clearError = false,
  }) {
    return OrderTripState(
      order: order ?? this.order,
      step: step ?? this.step,
      proofPath: clearProof ? null : (proofPath ?? this.proofPath),
      busy: busy ?? this.busy,
      error: clearError ? null : (error ?? this.error),
      checklist: checklist ?? this.checklist,
      codeSent: codeSent ?? this.codeSent,
    );
  }
}

final deliveryCodeServiceProvider = Provider<DeliveryCodeService>(
  (ref) =>
      EnvConfig.useMock ? DemoDeliveryCodeService() : DeliveryCodeService(),
);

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
      // Opened from a notification or the orders list.
      final res = await _ref.read(driverOrdersRepositoryProvider).get(orderId);
      order = res.fold((_) => null, (o) => o);
    }
    if (!mounted) return;
    if (order == null || order.stops.isEmpty) {
      _ref.read(endedOfferProvider.notifier).state = [orderId];
      return;
    }
    state = OrderTripState(
      order: order,
      step: order.isOffer ? TripStep.offer : _stepFor(order),
    );
  }

  static TripStep _stepFor(DriverOrder order) {
    final next = order.nextStop;
    if (next == null || !order.isActive) return TripStep.complete;
    return next.isPickup ? TripStep.toPickup : TripStep.toDropoff;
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
    if (s == null) return tr('Order missing');
    state = s.copyWith(busy: true, clearError: true);
    final err = await _ref.read(homeOrdersProvider.notifier).accept(s.order.id);
    if (err != null) {
      state = state?.copyWith(busy: false, error: err);
      return err;
    }
    // Joined the queue: show this order, not the driver's current trip.
    final home = _ref.read(homeOrdersProvider).active;
    final DriverOrder active;
    if (home != null && home.id == s.order.id) {
      active = home;
    } else {
      final res =
          await _ref.read(driverOrdersRepositoryProvider).get(s.order.id);
      active = res.fold((_) => s.order, (o) => o);
    }
    if (!mounted) return null;
    state = OrderTripState(order: active, step: _stepFor(active));
    return null;
  }

  Future<String?> reject() async {
    final s = state;
    if (s == null) return tr('Order missing');
    return _ref.read(homeOrdersProvider.notifier).reject(s.order.id);
  }

  Future<Position?> _gps() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }
      return Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> arrivedPickup() async {
    final s = state;
    if (s == null) return tr('Order missing');
    state = s.copyWith(busy: true, clearError: true);
    final pos = await _gps();
    if (pos == null) {
      state = state?.copyWith(busy: false, error: 'location_required');
      return 'location_required';
    }
    final result = await _ref.read(driverOrdersRepositoryProvider).markArrived(
          orderId: s.order.id,
          detailId: s.stop.detailIds.first,
          stopType: 'pickup',
          latitude: pos.latitude,
          longitude: pos.longitude,
        );
    if (!mounted) return null;
    return result.fold(
      (f) {
        final text = apiFailureText(code: f.code, message: f.message);
        state = state?.copyWith(busy: false, error: text);
        return text;
      },
      (order) {
        state = OrderTripState(
          order: order,
          step: TripStep.confirmPickup,
          checklist: {},
        );
        _ref.read(homeOrdersProvider.notifier).refresh();
        return null;
      },
    );
  }

  Future<String?> continueToDelivery() async {
    final s = state;
    if (s == null) return tr('Order missing');
    if (s.checklist.length < 3) {
      return tr('Complete the pickup checklist first.');
    }
    state = s.copyWith(busy: true, clearError: true);
    final result = await _ref
        .read(driverOrdersRepositoryProvider)
        .markPickedUp(s.order.id, s.stop.detailIds.first);
    if (!mounted) return null;
    return result.fold(
      (f) {
        state = state?.copyWith(busy: false, error: f.message);
        return f.message;
      },
      (order) {
        state = OrderTripState(order: order, step: _stepFor(order));
        _ref.read(homeOrdersProvider.notifier).refresh();
        return null;
      },
    );
  }

  Future<String?> arrivedDropoff() async {
    final s = state;
    if (s == null) return tr('Order missing');
    state = s.copyWith(busy: true, clearError: true);
    final pos = await _gps();
    if (pos == null) {
      state = state?.copyWith(busy: false, error: 'location_required');
      return 'location_required';
    }
    final result = await _ref.read(driverOrdersRepositoryProvider).markArrived(
          orderId: s.order.id,
          detailId: s.stop.detailIds.first,
          stopType: 'dropoff',
          latitude: pos.latitude,
          longitude: pos.longitude,
        );
    if (!mounted) return null;
    return result.fold(
      (f) {
        final text = apiFailureText(code: f.code, message: f.message);
        state = state?.copyWith(busy: false, error: text);
        return text;
      },
      (order) {
        state = OrderTripState(
          order: order,
          step: TripStep.uploadProof,
        );
        _ref.read(homeOrdersProvider.notifier).refresh();
        return null;
      },
    );
  }

  Future<String?> cancelAfterWait({String? reason}) async {
    final s = state;
    if (s == null) return tr('Order missing');
    state = s.copyWith(busy: true, clearError: true);
    final pos = await _gps();
    if (pos == null) {
      state = state?.copyWith(busy: false, error: 'location_required');
      return 'location_required';
    }
    final result =
        await _ref.read(driverOrdersRepositoryProvider).cancelAtDropoff(
              orderId: s.order.id,
              latitude: pos.latitude,
              longitude: pos.longitude,
              reason: reason,
            );
    if (!mounted) return null;
    return result.fold(
      (f) {
        final text = apiFailureText(code: f.code, message: f.message);
        state = state?.copyWith(busy: false, error: text);
        return text;
      },
      (payload) {
        final fee = payload.fee?['cancellation_fee_total'];
        state = OrderTripState(order: payload.order, step: TripStep.complete);
        invalidateDriverOrdersLists(_ref);
        invalidateDriverEarnings(_ref);
        _ref.read(homeOrdersProvider.notifier).refresh();
        if (fee != null) {
          return 'cancelled_with_fee:$fee';
        }
        return null;
      },
    );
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
    state = s.copyWith(step: TripStep.confirmOtp, codeSent: false);
    sendCode();
  }

  /// SMS to the receiver of this drop-off; also used for "Resend".
  Future<String?> sendCode() async {
    final s = state;
    final phone = s?.stop.phone;
    if (s == null || phone == null || phone.isEmpty) {
      return 'delivery_code_unavailable';
    }
    state = s.copyWith(busy: true, codeSent: false, clearError: true);
    try {
      await _ref.read(deliveryCodeServiceProvider).send(phone);
      if (mounted) state = state?.copyWith(busy: false, codeSent: true);
      return null;
    } on FirebaseAuthException catch (e) {
      final text = e.message ?? e.code;
      if (mounted) state = state?.copyWith(busy: false, error: text);
      return text;
    }
  }

  Future<String?> confirmDelivery(String code) async {
    final s = state;
    if (s == null) return tr('Order missing');
    if (code.length != 6 || int.tryParse(code) == null) {
      return tr('Enter the 6-digit delivery code.');
    }

    state = s.copyWith(busy: true, clearError: true);
    String token;
    try {
      token = await _ref.read(deliveryCodeServiceProvider).tokenFor(code);
    } on FirebaseAuthException {
      if (mounted) state = state?.copyWith(busy: false);
      return 'delivery_code_invalid';
    }
    if (!mounted) return null;
    final result =
        await _ref.read(driverOrdersRepositoryProvider).markDelivered(
              orderId: s.order.id,
              detailId: s.stop.detailIds.first,
              deliveryCode: token,
              proofPath: s.proofPath,
            );
    if (!mounted) return null;
    return result.fold(
      (f) {
        state = state?.copyWith(busy: false);
        return apiFailureText(code: f.code, message: f.message);
      },
      (order) {
        state = OrderTripState(order: order, step: _stepFor(order));
        if (order.isActive) return null;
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

bool proofFileExists(String? path) => path != null && File(path).existsSync();

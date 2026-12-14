import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/localization/api_messages.dart';
import '../../../../core/network/dio_client.dart';
import '../../../availability/presentation/providers/online_status_provider.dart';
import '../../data/datasources/driver_orders_remote_data_source.dart';
import '../../data/repositories/driver_orders_repository_impl.dart';
import '../../data/repositories/mock_driver_orders_repository.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/repositories/driver_orders_repository.dart';
import 'driver_orders_list_providers.dart';

final driverOrdersRepositoryProvider = Provider<DriverOrdersRepository>((ref) {
  if (EnvConfig.useMock) return MockDriverOrdersRepository();
  return DriverOrdersRepositoryImpl(
    DriverOrdersRemoteDataSource(ref.watch(dioProvider)),
  );
});

class HomeOrdersState {
  const HomeOrdersState({
    this.offer,
    this.active,
    this.queued = const [],
    this.acceptsOffers = true,
    this.offerCount = 0,
    this.loading = false,
    this.acting = false,
    this.error,
  });

  final DriverOrder? offer;
  final DriverOrder? active;

  /// Accepted Standard orders waiting behind [active], in work order.
  final List<DriverOrder> queued;

  /// False on a Rush order or with a full queue: no new offers.
  final bool acceptsOffers;

  /// Total nearby available offers (badge / counter).
  final int offerCount;
  final bool loading;
  final bool acting;
  final String? error;

  HomeOrdersState copyWith({
    DriverOrder? offer,
    DriverOrder? active,
    List<DriverOrder>? queued,
    bool? acceptsOffers,
    int? offerCount,
    bool? loading,
    bool? acting,
    String? error,
    bool clearOffer = false,
    bool clearActive = false,
    bool clearError = false,
  }) {
    return HomeOrdersState(
      offer: clearOffer ? null : (offer ?? this.offer),
      active: clearActive ? null : (active ?? this.active),
      queued: queued ?? this.queued,
      acceptsOffers: acceptsOffers ?? this.acceptsOffers,
      offerCount: offerCount ?? this.offerCount,
      loading: loading ?? this.loading,
      acting: acting ?? this.acting,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Last offer that ended while a driver may be looking at it (taken by another
/// driver, cancelled or expired). The offer page closes itself on it.
/// A fresh list each time, so the same order can be reported twice.
/// Most Standard orders a driver may hold at once (server: order.max_standard_queue).
const maxQueuedOrders = 5;

final endedOfferProvider = StateProvider<List<String>>((ref) => const []);

class HomeOrdersController extends Notifier<HomeOrdersState> {
  /// Only the newest refresh may write, so a slow reply cannot undo a newer one.
  int _ticket = 0;

  // One server re-sync per offline answer, so a failing PATCH never loops.
  bool _resyncing = false;

  @override
  HomeOrdersState build() {
    ref.listen<bool>(onlineStatusProvider, (prev, next) => refresh());
    Future.microtask(refresh);
    return const HomeOrdersState();
  }

  Future<void> refresh() async {
    final ticket = ++_ticket;
    final online = ref.read(onlineStatusProvider);
    state = state.copyWith(
      loading: online && state.offer == null && state.active == null,
    );
    final repo = ref.read(driverOrdersRepositoryProvider);
    final status = ref.read(onlineStatusProvider.notifier);

    // The current trip loads even when the app thinks it is offline
    // (for example after a reinstall); offers need the driver to be free.
    final activeRes = await repo.active();
    if (ticket != _ticket) return;
    final activeFailure = activeRes.fold((f) => f, (_) => null);
    if (activeFailure != null) {
      state = online
          ? state.copyWith(loading: false, error: activeFailure.message)
          : const HomeOrdersState();
      return;
    }
    final active = activeRes
        .getOrElse(() => const [])
        .where((o) => o.isActive)
        .toList(growable: false);
    // Current trip first, then the Standard orders waiting in the queue.
    final current = active.isEmpty ? null : active.first;
    final queued = active.skip(1).toList(growable: false);
    final takesMore = active.isEmpty ||
        (!active.any((o) => o.isRush) && active.length < maxQueuedOrders);
    if (current != null) {
      // Keeps the GPS updates of this trip running for the customer.
      status.sync(true);
    }
    if (current != null && !takesMore) {
      state = HomeOrdersState(
        active: current,
        queued: queued,
        acceptsOffers: false,
      );
      return;
    }
    if (!online) {
      state = HomeOrdersState(active: current, queued: queued);
      return;
    }

    final availableRes = await repo.available();
    if (ticket != _ticket) return;
    availableRes.fold(
      (f) {
        if (f.code == 'driver_offline') {
          if (current == null) {
            status.sync(false);
          } else if (!_resyncing) {
            // The phone shows online during a trip, but the server says
            // offline: tell the server so new offers reach this driver.
            _resyncing = true;
            status.setOnline(true).then((err) {
              if (err == null) refresh();
              Future.delayed(
                const Duration(seconds: 30),
                () => _resyncing = false,
              );
            });
          }
          state = HomeOrdersState(active: current, queued: queued);
          return;
        }
        state = state.copyWith(
          loading: false,
          error: f.message,
          active: current,
          queued: queued,
        );
      },
      (offers) {
        // Home only surfaces Accept/Reject offers (awaiting_driver),
        // never mid-trip / inactive / expired rows.
        final actionable = offers
            .where(
              (o) =>
                  o.isOffer &&
                  (o.offerExpiresAt == null ||
                      o.offerExpiresAt!.isAfter(DateTime.now())),
            )
            .toList(growable: false);
        state = HomeOrdersState(
          active: current,
          queued: queued,
          offer: actionable.isEmpty ? null : actionable.first,
          offerCount: actionable.length,
        );
      },
    );
  }

  /// Another driver took it, or it was cancelled or expired.
  void offerClosed(String orderId) {
    if (orderId.isEmpty) return;
    if (state.offer?.id == orderId) state = state.copyWith(clearOffer: true);
    ref.read(endedOfferProvider.notifier).state = [orderId];
    refresh();
  }

  Future<String?> accept(String orderId) async {
    state = state.copyWith(acting: true, clearError: true);
    final result =
        await ref.read(driverOrdersRepositoryProvider).accept(orderId);
    return result.fold(
      (f) {
        final text = apiFailureText(code: f.code, message: f.message);
        state = state.copyWith(acting: false);
        if (f.code == 'order_unavailable' || f.code == 'not_found') {
          offerClosed(orderId);
        } else {
          refresh();
        }
        return text;
      },
      (order) {
        invalidateDriverOrdersLists(ref);
        if (state.active != null) {
          // Joined the queue behind the current trip.
          state = state.copyWith(acting: false, clearOffer: true);
          refresh();
          return null;
        }
        _ticket++;
        state = HomeOrdersState(active: order, offerCount: 0);
        refresh();
        return null;
      },
    );
  }

  Future<String?> reject(String orderId) async {
    state = state.copyWith(acting: true, clearError: true);
    final result =
        await ref.read(driverOrdersRepositoryProvider).reject(orderId);
    return result.fold(
      (f) {
        state = state.copyWith(acting: false, error: f.message);
        return f.message;
      },
      (_) {
        state = state.copyWith(acting: false, clearOffer: true);
        invalidateDriverOrdersLists(ref);
        refresh();
        return null;
      },
    );
  }
}

final homeOrdersProvider =
    NotifierProvider<HomeOrdersController, HomeOrdersState>(
  HomeOrdersController.new,
);

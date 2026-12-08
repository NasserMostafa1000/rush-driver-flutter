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
    this.offerCount = 0,
    this.loading = false,
    this.acting = false,
    this.error,
  });

  final DriverOrder? offer;
  final DriverOrder? active;
  /// Total nearby available offers (badge / counter).
  final int offerCount;
  final bool loading;
  final bool acting;
  final String? error;

  HomeOrdersState copyWith({
    DriverOrder? offer,
    DriverOrder? active,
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
final endedOfferProvider = StateProvider<List<String>>((ref) => const []);

class HomeOrdersController extends Notifier<HomeOrdersState> {
  /// Only the newest refresh may write, so a slow reply cannot undo a newer one.
  int _ticket = 0;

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
    if (active.isNotEmpty) {
      state = HomeOrdersState(active: active.first);
      // Keeps the GPS updates of this trip running for the customer.
      status.sync(true);
      return;
    }
    if (!online) {
      state = const HomeOrdersState();
      return;
    }

    final availableRes = await repo.available();
    if (ticket != _ticket) return;
    availableRes.fold(
      (f) {
        if (f.code == 'driver_offline') {
          status.sync(false);
          return;
        }
        state = state.copyWith(loading: false, error: f.message);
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
        _ticket++;
        state = HomeOrdersState(active: order, offerCount: 0);
        invalidateDriverOrdersLists(ref);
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

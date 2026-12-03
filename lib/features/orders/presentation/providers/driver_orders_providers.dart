import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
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

class HomeOrdersController extends Notifier<HomeOrdersState> {
  @override
  HomeOrdersState build() {
    ref.listen<bool>(onlineStatusProvider, (prev, next) {
      if (next) {
        refresh();
      } else {
        state = const HomeOrdersState();
      }
    });

    if (ref.read(onlineStatusProvider)) {
      Future.microtask(refresh);
    }
    return const HomeOrdersState();
  }

  Future<void> refresh() async {
    if (!ref.read(onlineStatusProvider)) return;
    state = state.copyWith(loading: state.offer == null && state.active == null);
    final repo = ref.read(driverOrdersRepositoryProvider);
    final activeRes = await repo.active();
    final availableRes = await repo.available();
    activeRes.fold(
      (f) => state = state.copyWith(loading: false, error: f.message),
      (activeList) {
        availableRes.fold(
          (f) => state = state.copyWith(loading: false, error: f.message),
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
            final latestOffer =
                actionable.isEmpty ? null : actionable.first;
            final active =
                activeList.where((o) => o.isActive).toList(growable: false);
            state = HomeOrdersState(
              // Kept for map / trip resume — not rendered as a full home card.
              active: active.isEmpty ? null : active.first,
              offer: active.isNotEmpty ? null : latestOffer,
              offerCount: active.isNotEmpty ? 0 : actionable.length,
            );
          },
        );
      },
    );
  }

  Future<String?> accept(String orderId) async {
    state = state.copyWith(acting: true, clearError: true);
    final result =
        await ref.read(driverOrdersRepositoryProvider).accept(orderId);
    return result.fold(
      (f) {
        state = state.copyWith(acting: false, error: f.message);
        return f.message;
      },
      (order) {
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

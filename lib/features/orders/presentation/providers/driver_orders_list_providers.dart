import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/repositories/driver_orders_repository.dart';
import 'driver_orders_providers.dart';

/// Cached list per filter tab (smart cache — same TTL as Earnings).
final driverOrdersListProvider = FutureProvider.autoDispose
    .family<List<DriverOrder>, DriverOrdersScope>((ref, scope) async {
  keepSmartAlive(ref);

  final result =
      await ref.watch(driverOrdersRepositoryProvider).list(scope);
  return result.fold((f) => throw Exception(f.message), (orders) => orders);
});

/// Soft invalidate after trip actions so the next Orders open is fresh.
void invalidateDriverOrdersLists(Ref ref) {
  for (final scope in DriverOrdersScope.values) {
    ref.invalidate(driverOrdersListProvider(scope));
  }
}

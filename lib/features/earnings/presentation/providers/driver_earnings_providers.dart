import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/driver_earnings_remote_data_source.dart';
import '../../data/repositories/driver_earnings_repository_impl.dart';
import '../../data/repositories/mock_driver_earnings_repository.dart';
import '../../domain/entities/driver_earnings.dart';
import '../../domain/repositories/driver_earnings_repository.dart';

final driverEarningsRepositoryProvider =
    Provider<DriverEarningsRepository>((ref) {
  if (EnvConfig.useMock) return MockDriverEarningsRepository();
  return DriverEarningsRepositoryImpl(
    DriverEarningsRemoteDataSource(ref.watch(dioProvider)),
  );
});

/// Smart-cached earnings per period tab (Today / 7d / Month).
final driverEarningsProvider = FutureProvider.autoDispose
    .family<DriverEarnings, EarningsPeriod>((ref, period) async {
  keepSmartAlive(ref);
  final result =
      await ref.watch(driverEarningsRepositoryProvider).summary(period);
  return result.fold((f) => throw Exception(f.message), (e) => e);
});

void invalidateDriverEarnings(Ref ref) {
  for (final period in EarningsPeriod.values) {
    ref.invalidate(driverEarningsProvider(period));
  }
}

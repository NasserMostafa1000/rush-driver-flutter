import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/driver_remote_data_source.dart';
import '../../data/repositories/driver_profile_repository_impl.dart';
import '../../data/repositories/mock_driver_profile_repository.dart';
import '../../domain/repositories/driver_profile_repository.dart';

final driverProfileRepositoryProvider = Provider<DriverProfileRepository>((ref) {
  if (EnvConfig.useMock) return MockDriverProfileRepository();
  return DriverProfileRepositoryImpl(
    DriverRemoteDataSource(ref.watch(dioProvider)),
  );
});

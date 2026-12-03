import 'package:dartz/dartz.dart';

import '../../../../core/utils/typedefs.dart';
import '../../domain/repositories/driver_online_repository.dart';

class MockDriverOnlineRepository implements DriverOnlineRepository {
  const MockDriverOnlineRepository();

  @override
  ResultFuture<bool> setOnline({
    required bool isOnline,
    double? latitude,
    double? longitude,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return Right(isOnline);
  }
}

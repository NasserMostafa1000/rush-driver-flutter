import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/repositories/driver_online_repository.dart';
import '../datasources/driver_online_remote_data_source.dart';

class DriverOnlineRepositoryImpl implements DriverOnlineRepository {
  const DriverOnlineRepositoryImpl(this._remote);

  final DriverOnlineRemoteDataSource _remote;

  @override
  ResultFuture<bool> setOnline({
    required bool isOnline,
    double? latitude,
    double? longitude,
  }) {
    return ResultMapper.guard(
      () => _remote.setOnline(
        isOnline: isOnline,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }
}

import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/driver_earnings.dart';
import '../../domain/repositories/driver_earnings_repository.dart';
import '../datasources/driver_earnings_remote_data_source.dart';

class DriverEarningsRepositoryImpl implements DriverEarningsRepository {
  const DriverEarningsRepositoryImpl(this._remote);

  final DriverEarningsRemoteDataSource _remote;

  @override
  ResultFuture<DriverEarnings> summary(EarningsPeriod period) =>
      ResultMapper.guard(() => _remote.summary(period));

  @override
  ResultFuture<void> requestWithdrawal(double amount) =>
      ResultMapper.guard(() => _remote.requestWithdrawal(amount));
}

import '../../../../core/utils/typedefs.dart';
import '../entities/driver_earnings.dart';

abstract interface class DriverEarningsRepository {
  /// `GET /driver/earnings?period=`
  ResultFuture<DriverEarnings> summary(EarningsPeriod period);

  /// `POST /driver/wallet/payouts`
  ResultFuture<void> requestWithdrawal(double amount);
}

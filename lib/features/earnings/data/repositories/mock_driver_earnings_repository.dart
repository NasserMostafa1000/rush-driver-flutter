import 'package:dartz/dartz.dart';

import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/driver_earnings.dart';
import '../../domain/repositories/driver_earnings_repository.dart';

class MockDriverEarningsRepository implements DriverEarningsRepository {
  @override
  ResultFuture<DriverEarnings> summary(EarningsPeriod period) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final series = switch (period) {
      EarningsPeriod.today => const [
          EarningsDayPoint(date: 't', label: 'Today', amount: 260, trips: 4),
        ],
      EarningsPeriod.week => const [
          EarningsDayPoint(date: '1', label: 'F', amount: 120, trips: 2),
          EarningsDayPoint(date: '2', label: 'S', amount: 190, trips: 3),
          EarningsDayPoint(date: '3', label: 'S', amount: 220, trips: 3),
          EarningsDayPoint(date: '4', label: 'M', amount: 210, trips: 3),
          EarningsDayPoint(date: '5', label: 'T', amount: 160, trips: 2),
          EarningsDayPoint(date: '6', label: 'W', amount: 140, trips: 2),
          EarningsDayPoint(date: '7', label: 'T', amount: 260, trips: 4),
        ],
      EarningsPeriod.month => [
          for (var i = 1; i <= 8; i++)
            EarningsDayPoint(
              date: '$i',
              label: '$i',
              amount: 80.0 + i * 15,
              trips: i % 3 + 1,
            ),
        ],
    };
    final net = series.fold<double>(0, (s, e) => s + e.amount);
    return Right(
      DriverEarnings(
        period: period,
        periodLabel: switch (period) {
          EarningsPeriod.today => '30 NOV 2026 · NET',
          EarningsPeriod.week => '30 OCT–5 NOV 2026 · NET',
          EarningsPeriod.month => '1 NOV–30 NOV 2026 · NET',
        },
        trips: series.fold<int>(0, (s, e) => s + e.trips),
        periodNet: net,
        series: series,
        availableBalance: 1000,
        withdrawnAmount: 300,
        pendingPayout: 0,
        totalEarnings: net,
      ),
    );
  }

  @override
  ResultFuture<void> requestWithdrawal(double amount) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return const Right(null);
  }
}

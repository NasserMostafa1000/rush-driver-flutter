import 'package:equatable/equatable.dart';

enum EarningsPeriod { today, week, month }

extension EarningsPeriodApi on EarningsPeriod {
  String get apiValue => switch (this) {
        EarningsPeriod.today => 'today',
        EarningsPeriod.week => '7d',
        EarningsPeriod.month => 'month',
      };

  String get label => switch (this) {
        EarningsPeriod.today => 'Today',
        EarningsPeriod.week => 'Last 7 days',
        EarningsPeriod.month => 'This month',
      };
}

class EarningsDayPoint extends Equatable {
  const EarningsDayPoint({
    required this.date,
    required this.label,
    required this.amount,
    required this.trips,
  });

  final String date;
  final String label;
  final double amount;
  final int trips;

  @override
  List<Object?> get props => [date, amount, trips];
}

class DriverEarnings extends Equatable {
  const DriverEarnings({
    required this.period,
    required this.periodLabel,
    required this.trips,
    required this.periodNet,
    required this.series,
    required this.availableBalance,
    required this.withdrawnAmount,
    required this.pendingPayout,
    required this.totalEarnings,
    this.currency = 'AED',
  });

  final EarningsPeriod period;
  final String periodLabel;
  final int trips;
  final double periodNet;
  final List<EarningsDayPoint> series;
  final double availableBalance;
  final double withdrawnAmount;
  final double pendingPayout;
  final double totalEarnings;
  final String currency;

  @override
  List<Object?> get props => [period, periodNet, trips, availableBalance];
}

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_earnings.dart';

abstract final class DriverEarningsModel {
  static DriverEarnings fromJson(
    Map<String, dynamic> json, {
    required EarningsPeriod period,
  }) {
    final seriesRaw = json['series'];
    final series = <EarningsDayPoint>[];
    if (seriesRaw is List) {
      for (final item in seriesRaw) {
        final m = Json.asMap(item);
        series.add(
          EarningsDayPoint(
            date: (m['date'] ?? '').toString(),
            label: (m['label'] ?? '').toString(),
            amount: Json.toDouble(m['amount']),
            trips: Json.toInt(m['trips']),
          ),
        );
      }
    }

    return DriverEarnings(
      period: period,
      periodLabel: (json['period_label'] ?? '').toString(),
      trips: Json.toInt(json['trips']),
      periodNet: Json.toDouble(json['period_net'] ?? json['total_earnings']),
      series: series,
      availableBalance: Json.toDouble(json['available_balance']),
      withdrawnAmount: Json.toDouble(json['withdrawn_amount']),
      pendingPayout: Json.toDouble(json['pending_payout']),
      totalEarnings: Json.toDouble(json['total_earnings']),
      currency: (json['currency'] ?? 'AED').toString().toUpperCase(),
    );
  }
}

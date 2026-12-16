import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/driver_earnings.dart';

class EarningsBarChart extends StatelessWidget {
  const EarningsBarChart({super.key, required this.points});

  final List<EarningsDayPoint> points;

  /// Avoid cramming 30+ month bars into one row (causes overflow / “errors”).
  List<EarningsDayPoint> _displayPoints() {
    if (points.length <= 8) return points;
    final bucketSize = (points.length / 7).ceil().clamp(1, points.length);
    final out = <EarningsDayPoint>[];
    for (var i = 0; i < points.length; i += bucketSize) {
      final chunk = points.skip(i).take(bucketSize).toList();
      final amount = chunk.fold<double>(0, (a, b) => a + b.amount);
      final trips = chunk.fold<int>(0, (a, b) => a + b.trips);
      out.add(
        EarningsDayPoint(
          date: chunk.first.date,
          label: chunk.first.label.length >= 3
              ? chunk.first.label.substring(0, 3)
              : chunk.first.label,
          amount: amount,
          trips: trips,
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = _displayPoints();
    if (display.isEmpty) {
      return SizedBox(
        height: 140,
        child: Center(
          child: Text(
            l10n.earningsNoData,
            style: const TextStyle(color: AppColors.grey500),
          ),
        ),
      );
    }

    final maxRaw =
        display.map((p) => p.amount).fold<double>(0, (a, b) => a > b ? a : b);
    final maxAmount = maxRaw < 1 ? 1.0 : maxRaw;

    return SizedBox(
      height: 168,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < display.length; i++) ...[
            Expanded(
              child: _Bar(
                point: display[i],
                maxAmount: maxAmount,
                highlight: i == display.length - 1,
                compact: display.length > 7,
              ),
            ),
            if (i < display.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.point,
    required this.maxAmount,
    required this.highlight,
    required this.compact,
  });

  final EarningsDayPoint point;
  final double maxAmount;
  final bool highlight;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final h = (point.amount / maxAmount) * 110;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          (!compact && point.amount > 0) ? point.amount.toStringAsFixed(0) : '',
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            color: highlight ? AppColors.primaryDeep : AppColors.grey500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: h.clamp(4, 110),
          decoration: BoxDecoration(
            color: highlight ? const Color(0xFF65A30D) : const Color(0xFFD9E9C8),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          point.label.isEmpty
              ? ''
              : (point.label.length > 3 ? point.label.substring(0, 1) : point.label),
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.grey500,
          ),
        ),
      ],
    );
  }
}

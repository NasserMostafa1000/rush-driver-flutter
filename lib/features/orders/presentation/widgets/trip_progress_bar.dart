import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/order_trip_providers.dart';

/// Pickup → Deliver stepper (supports multi drop-off labels).
class TripProgressBar extends StatelessWidget {
  const TripProgressBar({
    super.key,
    required this.step,
    this.dropoffCount = 1,
    this.dropoffIndex = 0,
  });

  final TripStep step;
  final int dropoffCount;
  final int dropoffIndex;

  bool get _pickupDone =>
      step == TripStep.toDropoff ||
      step == TripStep.uploadProof ||
      step == TripStep.confirmOtp ||
      step == TripStep.complete;

  bool get _deliverActive =>
      step == TripStep.toDropoff ||
      step == TripStep.uploadProof ||
      step == TripStep.confirmOtp;

  @override
  Widget build(BuildContext context) {
    final deliverLabel = dropoffCount > 1
        ? 'Deliver ${dropoffIndex + 1}/$dropoffCount'
        : 'Deliver';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          _Node(
            done: _pickupDone,
            active: !_pickupDone,
            icon: _pickupDone ? Icons.check_rounded : Icons.adjust_rounded,
            label: 'Pickup',
          ),
          Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.only(bottom: 18),
              color: _pickupDone ? AppColors.primary : AppColors.grey200,
            ),
          ),
          _Node(
            done: step == TripStep.complete,
            active: _deliverActive,
            icon: step == TripStep.complete
                ? Icons.check_rounded
                : Icons.location_on_rounded,
            label: deliverLabel,
          ),
        ],
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.done,
    required this.active,
    required this.icon,
    required this.label,
  });

  final bool done;
  final bool active;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = done || active ? AppColors.primary : AppColors.grey300;
    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: done || active ? AppColors.primary : AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(
            icon,
            size: 18,
            color: done || active ? AppColors.white : AppColors.grey400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: done || active ? AppColors.primaryDeep : AppColors.grey500,
          ),
        ),
      ],
    );
  }
}

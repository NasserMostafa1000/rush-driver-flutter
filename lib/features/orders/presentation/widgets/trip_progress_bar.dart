import 'package:flutter/material.dart';

import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/trip_stop.dart';
import '../providers/order_trip_providers.dart';

/// Pickup → Deliver stepper (numbered when there are several stops).
class TripProgressBar extends StatelessWidget {
  const TripProgressBar({
    super.key,
    required this.step,
    required this.stop,
  });

  final TripStep step;
  final TripStop stop;

  String _label(String text, bool current) =>
      current && stop.total > 1 ? '$text ${stop.index}/${stop.total}' : text;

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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          _Node(
            done: _pickupDone,
            active: !_pickupDone,
            icon: _pickupDone ? Icons.check_rounded : Icons.adjust_rounded,
            label: _label(tr('Pickup'), stop.isPickup),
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
            label: _label(tr('Deliver'), !stop.isPickup),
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

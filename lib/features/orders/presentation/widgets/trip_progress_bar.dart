import 'package:flutter/material.dart';

import '../../../../core/localization/tr.dart';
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
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          _Node(
            done: _pickupDone,
            active: !_pickupDone,
            icon:
                _pickupDone ? Icons.check_circle_rounded : Icons.adjust_rounded,
            label: _label(tr('Pickup'), stop.isPickup),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 2,
              color: _pickupDone
                  ? const Color(0xFF65A30D)
                  : const Color(0xFFE3EBDD),
            ),
          ),
          const SizedBox(width: 8),
          _Node(
            done: step == TripStep.complete,
            active: _deliverActive,
            icon: step == TripStep.complete
                ? Icons.check_circle_rounded
                : Icons.location_on_outlined,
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
    final on = done || active;
    final color = on ? const Color(0xFF65A30D) : const Color(0xFF71806B);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: on ? const Color(0xFF245501) : const Color(0xFF71806B),
          ),
        ),
      ],
    );
  }
}

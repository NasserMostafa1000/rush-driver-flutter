import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../orders/domain/entities/driver_order.dart';

/// Compact active trip summary: **one pickup**, then receivers.
class HomeActiveOrderCard extends StatelessWidget {
  const HomeActiveOrderCard({super.key, required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final receivers = order.receiverLabels;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route_rounded, color: AppColors.primaryDeep),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.homeActiveOrder,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
              Text(
                '#${order.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.grey500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.homePickup.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDeep.withValues(alpha: 0.7),
            ),
          ),
          Text(
            order.pickupLabel,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          Text(
            order.pickupAddressLine,
            style: const TextStyle(color: AppColors.grey500, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Text(
            order.receiverCount > 1
                ? 'RECEIVERS · ${order.receiverCount}'
                : l10n.homeDropOff(1).toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDeep.withValues(alpha: 0.7),
            ),
          ),
          Text(
            receivers.join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

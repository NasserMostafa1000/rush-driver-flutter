import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../orders/domain/entities/driver_order.dart';

/// The driver's orders in hand: the current trip, then the queued ones
/// in the order they will be worked.
class HomeQueueCard extends StatelessWidget {
  const HomeQueueCard({super.key, required this.current, required this.queued});

  final DriverOrder current;
  final List<DriverOrder> queued;

  @override
  Widget build(BuildContext context) {
    final all = [current, ...queued];
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.format_list_numbered_rounded,
                size: 20,
                color: AppColors.primaryDeep,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trf('Your orders ({count})', {'count': all.length}),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.grey900,
                  ),
                ),
              ),
              if (current.isRush)
                _Chip(text: tr('Rush'), color: AppColors.error),
            ],
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < all.length; i++)
            _Row(order: all[i], position: i + 1, isCurrent: i == 0),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.order,
    required this.position,
    required this.isCurrent,
  });

  final DriverOrder order;
  final int position;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final pickup =
        order.details.isEmpty ? '' : order.details.first.pickupAddress;
    return InkWell(
      onTap: () => context.push(RoutePaths.tripPath(order.id)),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor:
                  isCurrent ? AppColors.primaryDeep : AppColors.grey200,
              child: Text(
                '$position',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: isCurrent ? AppColors.white : AppColors.grey800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.grey900,
                    ),
                  ),
                  if (pickup.isNotEmpty)
                    Text(
                      pickup,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey500,
                      ),
                    ),
                ],
              ),
            ),
            _Chip(
              text: isCurrent ? tr('Current') : tr('In queue'),
              color: isCurrent ? AppColors.success : AppColors.grey500,
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

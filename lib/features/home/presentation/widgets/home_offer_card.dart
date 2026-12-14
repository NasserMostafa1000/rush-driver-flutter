import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../orders/domain/entities/driver_order.dart';

/// Collapsed home offer: **one pickup** + receivers count (Accept / Decline).
class HomeOfferCard extends StatelessWidget {
  const HomeOfferCard({
    super.key,
    required this.order,
    required this.onAccept,
    required this.onDecline,
    this.onOpen,
    this.busy = false,
  });

  final DriverOrder order;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback? onOpen;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expires = _expiresLabel(order);
    final receivers = order.receiverLabels;
    final receiverSummary = receivers.isEmpty
        ? '—'
        : receivers.length == 1
            ? receivers.first
            : '${receivers.take(2).join(' · ')}'
                '${receivers.length > 2 ? ' +${receivers.length - 2}' : ''}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.grey200),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.primaryDeep,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.serviceName ?? l10n.homeNewOffer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: AppColors.grey900,
                          ),
                        ),
                        Text(
                          '#${order.id}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grey500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (expires != null) ...[
                    const Icon(
                      Icons.timer_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      expires,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.grey400,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _MiniLine(
                icon: (order.pickupIsStore
                    ? Icons.storefront_rounded
                    : Icons.person_pin_circle_rounded),
                label: l10n.homePickup,
                value: order.pickupLabel,
              ),
              const SizedBox(height: 8),
              _MiniLine(
                icon: Icons.people_alt_outlined,
                label: order.receiverCount > 1
                    ? '${l10n.homeDropOff(order.receiverCount)} · ${order.receiverCount}'
                    : l10n.homeDropOff(1),
                value: receiverSummary,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (order.earning != null)
                    Text(
                      Formatters.money(order.earning!),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        fontSize: 15,
                      ),
                    ),
                  if (order.distanceKm != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      '${order.distanceKm!.toStringAsFixed(1)} ${tr('km')}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const Spacer(),
                  SizedBox(
                    height: 40,
                    child: OutlinedButton(
                      onPressed: busy ? null : onDecline,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.grey800,
                        side: const BorderSide(color: AppColors.grey300),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      child: Text(l10n.homeDecline),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: busy ? null : onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      child: busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Text(l10n.homeAccept),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _expiresLabel(DriverOrder order) {
    final at = order.offerExpiresAt;
    if (at == null) return null;
    final sec = at.difference(DateTime.now()).inSeconds;
    if (sec <= 0) return '00:00';
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _MiniLine extends StatelessWidget {
  const _MiniLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primaryDeep),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                  color: AppColors.primaryDeep.withValues(alpha: 0.7),
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grey900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

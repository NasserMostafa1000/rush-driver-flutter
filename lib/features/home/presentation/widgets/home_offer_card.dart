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

    const ink = Color(0xFF183A17);
    const muted = Color(0xFF71806B);
    const deep = Color(0xFF245501);
    final eta = (order.pickupMinutes ?? 0) + (order.deliveryMinutes ?? 0);

    Widget stat(String label, Widget value) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 9, color: muted)),
            const SizedBox(height: 4),
            value,
          ],
        );
    Widget divider() =>
        Container(width: 1, height: 24, color: const Color(0xFFE7EDDF));

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDDEBCB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A244700),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F6E7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: deep,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.serviceName ?? l10n.homeNewOffer,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '#${order.id}',
                            style: const TextStyle(fontSize: 10, color: muted),
                          ),
                        ],
                      ),
                    ),
                    if (expires != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FBF6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              tr('Expires in'),
                              style: const TextStyle(fontSize: 9, color: muted),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: deep,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  expires,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    letterSpacing: -0.7,
                                    color: deep,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _MiniLine(
                  dot: true,
                  label: l10n.homePickup,
                  value: order.pickupLabel,
                  sub: order.details.isEmpty
                      ? null
                      : order.details.first.pickupAddress,
                ),
                const SizedBox(height: 10),
                _MiniLine(
                  dot: false,
                  label: order.receiverCount > 1
                      ? '${l10n.homeDropOff(order.receiverCount)} · ${order.receiverCount}'
                      : l10n.homeDropOff(1),
                  value: receiverSummary,
                  sub: order.receiverCount > 1 || order.details.isEmpty
                      ? null
                      : order.details.first.dropoffAddress,
                ),
                const SizedBox(height: 12),
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FBF6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      stat(
                        tr('Total distance'),
                        Text(
                          order.distanceKm == null
                              ? '—'
                              : "${order.distanceKm!.toStringAsFixed(1)} ${tr("km")}",
                          style: const TextStyle(fontSize: 13, color: ink),
                        ),
                      ),
                      divider(),
                      stat(
                        tr('Est. time'),
                        Text(
                          eta > 0 ? "$eta ${tr("min")}" : '—',
                          style: const TextStyle(fontSize: 13, color: ink),
                        ),
                      ),
                      divider(),
                      stat(
                        tr('You’ll earn'),
                        Text(
                          order.earning == null
                              ? '—'
                              : Formatters.money(order.earning!),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: deep,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 46,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 96,
                        child: OutlinedButton(
                          onPressed: busy ? null : onDecline,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ink,
                            side: const BorderSide(color: Color(0xFFE3EBDD)),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          child: Text(l10n.homeDecline),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: busy ? null : onAccept,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B9608),
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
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
                ),
              ],
            ),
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
    required this.dot,
    required this.label,
    required this.value,
    this.sub,
  });

  final bool dot;
  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF65A30D);
    return Row(
      children: [
        SizedBox(
          width: 28,
          height: 34,
          child: Center(
            child: dot
                ? Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: green,
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: const Color(0xFFEAF5D8), width: 3),
                    ),
                  )
                : const Icon(Icons.location_on_outlined,
                    color: green, size: 24,),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF71806B),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Color(0xFF183A17)),
              ),
              if (sub != null && sub!.isNotEmpty && sub != value) ...[
                const SizedBox(height: 3),
                Text(
                  sub!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF71806B)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

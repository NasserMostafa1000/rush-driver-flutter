import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rush_map.dart';
import '../../../availability/presentation/providers/driver_live_position.dart';
import '../../../navigation/presentation/widgets/driver_street_route.dart';
import '../../domain/entities/driver_order.dart';

part 'orders_completed_card.dart';
part 'orders_cancelled_card.dart';
part 'orders_completed_summary.dart';
part 'orders_card_bits.dart';

class OrdersActiveCard extends StatelessWidget {
  const OrdersActiveCard({
    super.key,
    required this.order,
    required this.onTrack,
  });

  final DriverOrder order;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    final drop = order.details.isEmpty ? null : order.details.first;
    final l10n = context.l10n;
    // Where the driver is heading now: pickup N of M (many pickups) or the
    // single drop-off.
    final next = order.nextStop;
    final statusLabel = next == null
        ? (order.status == 'picked_up'
            ? l10n.ordersToCustomer
            : l10n.ordersToPickup)
        : next.isPickup
            ? (next.total > 1
                ? '${l10n.ordersToPickup} ${next.index}/${next.total}'
                : l10n.ordersToPickup)
            : l10n.ordersToCustomer;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '#${order.id}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              _Pill(label: statusLabel, color: AppColors.primarySoft),
            ],
          ),
          const SizedBox(height: 12),
          _Stop(
            icon: order.pickupIsStore
                ? Icons.storefront_rounded
                : Icons.person_pin_circle_rounded,
            title: order.pickupLabel,
            subtitle: order.pickupAddressLine,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < order.details.length; i++) ...[
            _Stop(
              icon: Icons.location_on_rounded,
              title:
                  order.details[i].receiverName ?? l10n.ordersReceiverN(i + 1),
              subtitle: order.details[i].dropoffAddress,
            ),
            if (i < order.details.length - 1) const SizedBox(height: 8),
          ],
          const SizedBox(height: 12),
          _TimelineRow(
            done: true,
            title: l10n.ordersAccepted,
            subtitle: order.serviceName ?? l10n.ordersRushDelivery,
          ),
          _TimelineRow(
            done: order.status == 'picked_up' || order.isCompleted,
            title: order.status == 'picked_up'
                ? l10n.ordersPickedUp
                : l10n.ordersPickupPending,
            subtitle: order.receiverCount > 1
                ? l10n.ordersPackagesCount(order.receiverCount)
                : l10n.ordersOneSealedBag,
          ),
          _TimelineRow(
            done: false,
            current: true,
            title: next != null
                ? '$statusLabel · ${next.name}'
                : drop?.receiverName == null
                    ? l10n.ordersOnTheWay
                    : l10n.ordersOnTheWayTo(drop!.receiverName!),
            subtitle: order.deliveryMinutes == null
                ? l10n.ordersLiveTracking
                : l10n.ordersEtaMin('${order.deliveryMinutes}'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                l10n.ordersNetEarnings,
                style: const TextStyle(color: AppColors.grey500),
              ),
              const Spacer(),
              Text(
                order.earning == null ? '—' : Formatters.money(order.earning!),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onTrack,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: Text(
                l10n.ordersTracking,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _MiniMap(order: order),
          const SizedBox(height: 8),
          Text(
            l10n.ordersOneAtATime,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.grey500),
          ),
        ],
      ),
    );
  }
}

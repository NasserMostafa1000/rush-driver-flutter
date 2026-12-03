part of 'order_trip_page.dart';

class _NavStep extends StatelessWidget {
  const _NavStep({
    required this.trip,
    required this.toPickup,
    required this.onArrived,
  });

  final OrderTripState trip;
  final bool toPickup;
  final VoidCallback onArrived;

  @override
  Widget build(BuildContext context) {
    final stop = toPickup
        ? trip.order.details.first
        : trip.currentDropoff;
    final title = toPickup
        ? (stop.storeName ?? stop.pickupAddress)
        : (stop.receiverName ?? stop.dropoffAddress);
    final subtitle = toPickup ? stop.pickupAddress : stop.dropoffAddress;
    final eta = toPickup
        ? trip.order.pickupMinutes
        : trip.order.deliveryMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TripMap(
          order: trip.order,
          phase: toPickup ? TripStep.toPickup : TripStep.toDropoff,
          dropoffIndex: trip.dropoffIndex,
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    toPickup ? 'Pickup arrival' : 'Delivery arrival',
                    style: const TextStyle(
                      color: AppColors.grey500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    eta == null ? '—' : '$eta min',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _AddrRow(
                icon: toPickup
                    ? Icons.storefront_rounded
                    : Icons.location_on_rounded,
                title: title,
                subtitle: subtitle,
              ),
              if (!toPickup &&
                  (stop.dropoffNotes?.trim().isNotEmpty ?? false)) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    stop.dropoffNotes!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Order', style: TextStyle(color: AppColors.grey500)),
                  const Spacer(),
                  Text(
                    '#${trip.order.id}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              if (!toPickup && trip.order.hasMultipleDropoffs) ...[
                const SizedBox(height: 8),
                Text(
                  'Drop-off ${trip.dropoffIndex + 1} of ${trip.order.receiverCount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDeep,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(
                        toPickup ? Icons.call_outlined : Icons.phone_outlined,
                        size: 18,
                      ),
                      label: Text(toPickup ? 'Call store' : 'Contact customer'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.grey800,
                        side: const BorderSide(color: AppColors.grey300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    ),
                  ),
                  if (toPickup) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.grey800,
                          side: const BorderSide(color: AppColors.grey300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text('Order details'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (!toPickup) ...[
          const SizedBox(height: 8),
          Text(
            trip.order.hasMultipleDropoffs
                ? 'Pickup complete · ${trip.order.receiverCount} packages · Prepaid'
                : 'Pickup complete · 1 sealed bag · Prepaid',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey500, fontSize: 12),
          ),
        ] else ...[
          const SizedBox(height: 10),
          Text(
            'Follow road signs and stop safely before using your phone.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey500.withValues(alpha: 0.95)),
          ),
        ],
        const SizedBox(height: 14),
        PrimaryButton(
          label: toPickup
              ? 'I’ve arrived at pickup'
              : 'I’ve arrived at delivery',
          onPressed: onArrived,
        ),
      ],
    );
  }
}

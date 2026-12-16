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
    final stop = trip.stop;
    final eta =
        toPickup ? trip.order.pickupMinutes : trip.order.deliveryMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TripMap(
          order: trip.order,
          target: stop,
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    toPickup ? tr('Pickup arrival') : tr('Delivery arrival'),
                    style: const TextStyle(
                      color: Color(0xFF71806B),
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    eta == null ? '—' : '$eta ${tr('min')}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Color(0xFF183A17),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _AddrRow(
                icon: toPickup
                    ? (trip.order.pickupIsStore
                        ? Icons.storefront_rounded
                        : Icons.person_pin_circle_rounded)
                    : Icons.location_on_rounded,
                title: stop.name,
                subtitle: stop.address,
              ),
              if (stop.notes?.trim().isNotEmpty ?? false) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    stop.notes!,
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
                  Text(
                    tr('Order'),
                    style: const TextStyle(color: AppColors.grey500),
                  ),
                  const Spacer(),
                  Text(
                    '#${trip.order.id}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              if (stop.total > 1) ...[
                const SizedBox(height: 8),
                Text(
                  trf(
                    toPickup ? 'Pickup {i} of {n}' : 'Drop-off {i} of {n}',
                    {'i': stop.index, 'n': stop.total},
                  ),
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
                      onPressed: stop.phone == null
                          ? null
                          : () =>
                              launchUrl(Uri(scheme: 'tel', path: stop.phone)),
                      icon: Icon(
                        toPickup ? Icons.call_outlined : Icons.phone_outlined,
                        size: 18,
                      ),
                      label: Text(
                        toPickup ? tr('Call store') : tr('Contact customer'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF183A17),
                        minimumSize: const Size.fromHeight(50),
                        side: const BorderSide(color: Color(0xFFE3EBDD)),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                  ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: stop.lat == null
                            ? null
                            : () async {
                                // Turn-by-turn inside Rush; "arrived" there runs
                                // the same GPS check as the button here.
                                final arrived =
                                    await Navigator.of(context).push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) => InAppNavigationPage(
                                      destination: LatLng(stop.lat!, stop.lng!),
                                      title: stop.name,
                                      subtitle: stop.address,
                                      isPickup: toPickup,
                                      destinationIsStore:
                                          toPickup && trip.order.pickupIsStore,
                                      isCar: ProviderScope.containerOf(context)
                                              .read(driverMarkerKindProvider) ==
                                          MapMarkerKind.car,
                                    ),
                                  ),
                                );
                                if (arrived ?? false) onArrived();
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF183A17),
                          minimumSize: const Size.fromHeight(50),
                          side: const BorderSide(color: Color(0xFFE3EBDD)),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(tr('Navigate')),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _OrderInfoCard(order: trip.order, stop: stop),
        if (!toPickup) ...[
          const SizedBox(height: 8),
          Text(
            '${tr('Pickup complete')} · ${_paymentLabel(trip.order)}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey500, fontSize: 12),
          ),
        ] else ...[
          const SizedBox(height: 10),
          Text(
            tr('Follow road signs and stop safely before using your phone.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey500.withValues(alpha: 0.95)),
          ),
        ],
        const SizedBox(height: 14),
        PrimaryButton(
          label: toPickup
              ? tr('I’ve arrived at pickup')
              : tr('I’ve arrived at delivery'),
          onPressed: onArrived,
        ),
      ],
    );
  }
}

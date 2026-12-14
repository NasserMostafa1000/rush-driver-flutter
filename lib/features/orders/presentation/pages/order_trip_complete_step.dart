part of 'order_trip_page.dart';

class _CompleteStep extends StatelessWidget {
  const _CompleteStep({
    required this.trip,
    required this.driverName,
    required this.onHome,
  });

  final OrderTripState trip;
  final String driverName;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final o = trip.order;
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: AppColors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          trf('Great delivery, {name}!', {'name': driverName}),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
        Text(
          'Order #${o.id} has been completed.',
          style: const TextStyle(color: AppColors.grey500),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Text(
                tr('YOU EARNED'),
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              Text(
                o.earning == null ? '—' : Formatters.money(o.earning!),
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 32,
                ),
              ),
              Text(
                tr('Added to your available balance'),
                style: const TextStyle(color: AppColors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AddrRow(
                icon: (o.pickupIsStore
                    ? Icons.storefront_rounded
                    : Icons.person_pin_circle_rounded),
                title: o.pickupLabel,
                subtitle: o.pickupAddressLine,
              ),
              const SizedBox(height: 10),
              Text(
                o.receiverCount > 1
                    ? 'RECEIVERS · ${o.receiverCount}'
                    : tr('DROP-OFF'),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 8),
              for (final d in o.details) ...[
                _AddrRow(
                  icon: Icons.location_on_rounded,
                  title: d.receiverName ?? d.dropoffAddress,
                  subtitle: d.dropoffAddress,
                ),
                const SizedBox(height: 8),
              ],
              if (o.distanceKm != null || o.deliveryMinutes != null) ...[
                const Divider(height: 20, color: AppColors.grey200),
                Text(
                  '${trf('Total journey: {km} km', {'km': o.distanceKm?.toStringAsFixed(1) ?? '—'})}'
                  '${o.deliveryMinutes != null ? ' · ${o.deliveryMinutes} ${tr('min')}' : ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey700,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Delivered · OTP confirmed',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          tr('No active delivery. Ready for your next opportunity.'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.grey500),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: tr('Return Home'), onPressed: onHome),
      ],
    );
  }
}

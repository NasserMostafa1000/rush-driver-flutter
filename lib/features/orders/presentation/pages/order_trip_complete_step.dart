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
    const ink = Color(0xFF183A17);
    const muted = Color(0xFF71806B);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 108,
            height: 108,
            decoration: const BoxDecoration(
              color: Color(0xFFF0F6E7),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: Color(0xFFD9E9C8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Color(0xFF65A30D),
                size: 38,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          trf('Great delivery, {name}!', {'name': driverName}),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 27,
            height: 1.15,
            letterSpacing: -0.7,
            color: ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          trf('Order #{id} has been completed.', {'id': o.id}),
          style: const TextStyle(fontSize: 13, height: 1.4, color: muted),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF6B9608),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                tr('YOU EARNED'),
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.4,
                  color: Color(0xFFD5E6C4),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                o.earning == null ? '—' : Formatters.money(o.earning!),
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 40,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr('Added to your available balance'),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Color(0xFFD5E6C4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
                  fontWeight: FontWeight.w700,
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
                const Divider(height: 20, color: Color(0xFFE3EBDD)),
                Row(
                  children: [
                    Text(
                      tr('Delivered'),
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                    const Spacer(),
                    Text(
                      Formatters.dateTime(
                        (o.deliveredAt ?? DateTime.now()).toLocal(),
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${trf('Total journey: {km} km', {
                        'km': o.distanceKm?.toStringAsFixed(1) ?? '—',
                      })}'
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
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F6E7),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    tr('Delivered · OTP confirmed'),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF245501),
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
          style: const TextStyle(fontSize: 12, height: 1.4, color: muted),
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: tr('Return Home'), onPressed: onHome),
      ],
    );
  }
}

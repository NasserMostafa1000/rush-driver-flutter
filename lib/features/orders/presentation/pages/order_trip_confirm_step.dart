part of 'order_trip_page.dart';

class _ConfirmPickupStep extends StatelessWidget {
  const _ConfirmPickupStep({
    required this.trip,
    required this.onToggle,
    required this.onContinue,
  });

  final OrderTripState trip;
  final ValueChanged<int> onToggle;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final o = trip.order;
    final next = o.details.first;
    final items = [
      ('Order number matches', '#${o.id} on the merchant receipt'),
      (
        o.receiverCount > 1
            ? '${o.receiverCount} packages collected'
            : '1 sealed food bag collected',
        o.receiverCount > 1
            ? 'One pickup · ${o.receiverCount} receivers · keep upright'
            : 'Seal intact · Items kept upright',
      ),
      ('I have collected the package', 'Ready for the customer delivery'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'All set at ${o.pickupLabel}?',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: AppColors.primaryDeep,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          o.receiverCount > 1
              ? 'One pickup — then deliver to ${o.receiverCount} receivers.'
              : 'Check your package before leaving.',
          style: const TextStyle(color: AppColors.grey500),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '#${o.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.grey500,
                  ),
                ),
              ),
              _AddrRow(
                icon: Icons.storefront_rounded,
                title: o.pickupLabel,
                subtitle: o.pickupAddressLine,
              ),
              const SizedBox(height: 8),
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
                    'Prepaid • No cash to collect',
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
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pickup checklist',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < items.length; i++)
                CheckboxListTile(
                  value: trip.checklist.contains(i),
                  onChanged: (_) => onToggle(i),
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  title: Text(
                    items[i].$1,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(items[i].$2),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Arrived at pickup',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Next: ${next.receiverName ?? next.dropoffAddress}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                next.dropoffAddress,
                style: const TextStyle(color: AppColors.grey500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Continue to delivery',
          onPressed: trip.busy ? null : onContinue,
          isLoading: trip.busy,
        ),
      ],
    );
  }
}

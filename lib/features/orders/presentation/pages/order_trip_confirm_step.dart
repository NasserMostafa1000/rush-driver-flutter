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
    final stop = trip.stop;
    final open = o.stops.where((s) => !s.done).toList(growable: false);
    final next = open.length > 1 ? open[1] : stop;
    final packages = stop.detailIds.length;
    final items = [
      (
        tr('Order number matches'),
        trf('#{id} on the merchant receipt', {'id': o.id})
      ),
      (
        packages > 1 ? '$packages packages collected' : '1 package collected',
        'Sealed · Items kept upright',
      ),
      (
        tr('I have collected the package'),
        tr('Ready for the customer delivery')
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          trf('All set at {name}?', {'name': stop.name}),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: AppColors.primaryDeep,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          stop.total > 1
              ? trf('Pickup {i} of {n}.', {'i': stop.index, 'n': stop.total})
              : tr('Check your package before leaving.'),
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
                icon: (o.pickupIsStore
                    ? Icons.storefront_rounded
                    : Icons.person_pin_circle_rounded),
                title: stop.name,
                subtitle: stop.address,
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
                  child: Text(
                    _paymentLabel(o),
                    style: const TextStyle(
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
              Text(
                tr('Pickup checklist'),
                style:
                    const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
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
              Text(
                tr('Arrived at pickup'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Next: ${next.name}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                next.address,
                style: const TextStyle(color: AppColors.grey500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: next.isPickup
              ? tr('Continue to next pickup')
              : tr('Continue to delivery'),
          onPressed: trip.busy ? null : onContinue,
          isLoading: trip.busy,
        ),
      ],
    );
  }
}

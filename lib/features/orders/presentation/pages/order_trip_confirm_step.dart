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

    const ink = Color(0xFF183A17);
    const muted = Color(0xFF71806B);
    const deep = Color(0xFF245501);
    const soft = Color(0xFFF0F6E7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          trf('All set at {name}?', {'name': stop.name}),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 24,
            height: 1.15,
            letterSpacing: -0.7,
            color: ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          stop.total > 1
              ? trf('Pickup {i} of {n}.', {'i': stop.index, 'n': stop.total})
              : tr('Check your package before leaving.'),
          style: const TextStyle(fontSize: 13, height: 1.4, color: muted),
        ),
        const SizedBox(height: 24),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    tr('Order identifier'),
                    style: const TextStyle(fontSize: 12, color: muted),
                  ),
                  const Spacer(),
                  Text(
                    '#${o.id}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _AddrRow(
                icon: (o.pickupIsStore
                    ? Icons.storefront_outlined
                    : Icons.person_pin_circle_outlined),
                title: stop.name,
                subtitle: stop.address,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  _paymentLabel(o),
                  style: const TextStyle(fontSize: 10, color: deep),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Pickup checklist'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  height: 1.4,
                  color: ink,
                ),
              ),
              for (var i = 0; i < items.length; i++) ...[
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => onToggle(i),
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: soft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          trip.checklist.contains(i)
                              ? Icons.check_box_outlined
                              : Icons.check_box_outline_blank_rounded,
                          size: 20,
                          color: deep,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              items[i].$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                height: 1.4,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              items[i].$2,
                              style: const TextStyle(
                                fontSize: 11,
                                height: 1.4,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Milestone(
                done: true,
                title: tr('Arrived at pickup'),
                subtitle: stop.name,
              ),
              const SizedBox(height: 16),
              _Milestone(
                done: false,
                title: "${tr("Next")}: ${next.name}",
                subtitle: next.address,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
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

class _Milestone extends StatelessWidget {
  const _Milestone({
    required this.done,
    required this.title,
    required this.subtitle,
  });

  final bool done;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          done
              ? Icons.check_circle_outline_rounded
              : Icons.radio_button_unchecked,
          size: 20,
          color: done ? const Color(0xFF65A30D) : const Color(0xFF71806B),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  height: 1.4,
                  color: Color(0xFF183A17),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: Color(0xFF71806B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

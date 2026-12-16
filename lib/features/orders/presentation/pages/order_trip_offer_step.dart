part of 'order_trip_page.dart';

class _OfferStep extends StatefulWidget {
  const _OfferStep({
    required this.trip,
    required this.onAccept,
    required this.onDecline,
    required this.busy,
  });

  final OrderTripState trip;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final bool busy;

  @override
  State<_OfferStep> createState() => _OfferStepState();
}

class _OfferStepState extends State<_OfferStep> {
  bool _agreed = true;

  @override
  Widget build(BuildContext context) {
    final o = widget.trip.order;
    final expires = o.offerExpiresAt;
    final left = expires?.difference(DateTime.now());
    final timer = left == null
        ? null
        : '${left.inMinutes.clamp(0, 99).toString().padLeft(2, '0')}:'
            '${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    final bagLabel = o.receiverCount > 1
        ? '${o.receiverCount} packages · ${_paymentLabel(o)}'
        : '1 package · ${_paymentLabel(o)}';

    final cashTotal = (o.cashToCollect ?? 0) +
        o.dropoffs.fold<double>(0, (sum, d) => sum + d.collectAmount);
    const ink = Color(0xFF183A17);
    const muted = Color(0xFF71806B);
    const deep = Color(0xFF245501);
    const soft = Color(0xFFF0F6E7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (timer != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: soft,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    tr('New delivery offer'),
                    style: const TextStyle(fontSize: 10, color: deep),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    trf('Expires in {t}', {'t': timer}),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: deep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: _TripMap(order: o, target: widget.trip.stop),
        ),
        const SizedBox(height: 24),
        _OrderInfoCard(order: o),
        const SizedBox(height: 24),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in o.pickups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AddrRow(
                    icon: (o.pickupIsStore
                        ? Icons.storefront_outlined
                        : Icons.person_pin_circle_outlined),
                    title: s.name,
                    subtitle: s.address,
                  ),
                ),
              if (o.receiverCount > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'RECEIVERS · ${o.receiverCount}',
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.5,
                      color: muted,
                    ),
                  ),
                ),
              for (var i = 0; i < o.details.length; i++) ...[
                _AddrRow(
                  icon: Icons.location_on_outlined,
                  title: o.details[i].receiverName ?? 'Receiver ${i + 1}',
                  subtitle: o.details[i].dropoffAddress,
                ),
                if (i < o.details.length - 1) const SizedBox(height: 12),
              ],
              const SizedBox(height: 10),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE3EBDD)),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Metric(
                      value: o.distanceKm == null
                          ? '—'
                          : '${o.distanceKm!.toStringAsFixed(1)} ${tr('km')}',
                      label: tr('Total distance'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Metric(
                      value: o.pickupMinutes == null
                          ? '—'
                          : '${o.pickupMinutes} ${tr('min')}',
                      label: tr('Estimated trip'),
                    ),
                  ),
                ],
              ),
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
          child: _EarningsBreakdown(order: o),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: soft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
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
                    bagLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ink,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    cashTotal > 0
                        ? '${tr('Collect')} ${Formatters.money(cashTotal)} ${tr('in cash')}'
                        : tr('No cash collection'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        InkWell(
          onTap: () => setState(() => _agreed = !_agreed),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _agreed
                      ? Icons.check_box_outlined
                      : Icons.check_box_outline_blank,
                  size: 20,
                  color: const Color(0xFF6B9608),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: tr('I agree to the Driver '),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: tr(
                            'Terms & Conditions, Privacy Policy, and Disclaimer.',
                          ),
                          style: const TextStyle(color: Color(0xFF6B9608)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.busy ? null : widget.onDecline,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: AppColors.white,
                  foregroundColor: ink,
                  side: const BorderSide(color: Color(0xFFE3EBDD)),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: Text(tr('Decline')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: (!_agreed || widget.busy) ? null : widget.onAccept,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: const Color(0xFF6B9608),
                  foregroundColor: AppColors.white,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: widget.busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : Text(tr('Accept delivery')),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: Color(0xFF183A17),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF71806B),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

/// What the customer paid, what RUSH keeps, and what the driver nets.
class _EarningsBreakdown extends StatelessWidget {
  const _EarningsBreakdown({required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF183A17);
    const muted = Color(0xFF71806B);
    final o = order;
    final total = o.total;
    final commission = o.appCommission ?? 0;
    final net = o.earning ??
        (total == null
            ? null
            : (total - commission - o.rushFee).clamp(0, double.infinity));

    Widget line(String label, String value, {Color color = muted}) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
              ),
              Text(value, style: TextStyle(fontSize: 12, color: color)),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (total != null) ...[
          line(tr('Customer pays'), Formatters.money(total), color: ink),
          if (commission > 0)
            line(tr('App commission'), '− ${Formatters.money(commission)}'),
          if (o.rushFee > 0)
            line(
              tr('Rush In Minutes fee'),
              '− ${Formatters.money(o.rushFee)}',
            ),
          const Divider(height: 14, thickness: 1, color: Color(0xFFE3EBDD)),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                tr('Net driver earnings'),
                style: const TextStyle(fontSize: 12, color: muted),
              ),
            ),
            Text(
              net == null ? '—' : Formatters.money(net.toDouble()),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ],
        ),
        if (o.tipAmount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              trf('Includes a {t} tip from the customer', {
                't': Formatters.money(o.tipAmount),
              }),
              style: const TextStyle(fontSize: 10, color: muted),
            ),
          ),
        if (o.paymentMethod == 'cash' && commission + o.rushFee > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              trf(
                'Cash order: you keep the cash and {f} is deducted from your wallet.',
                {'f': Formatters.money(commission + o.rushFee)},
              ),
              style: const TextStyle(fontSize: 10, color: muted),
            ),
          ),
      ],
    );
  }
}

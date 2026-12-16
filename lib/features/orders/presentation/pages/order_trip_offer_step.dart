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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (timer != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              trf('New delivery offer  ·  Expires in {t}', {'t': timer}),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDeep,
              ),
            ),
          ),
        _TripMap(order: o, target: widget.trip.stop),
        const SizedBox(height: 14),
        _OrderInfoCard(order: o),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in o.pickups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: _AddrRow(
                    icon: (o.pickupIsStore
                        ? Icons.storefront_rounded
                        : Icons.person_pin_circle_rounded),
                    title: s.name,
                    subtitle: s.address,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                o.receiverCount > 1
                    ? 'RECEIVERS · ${o.receiverCount}'
                    : tr('DROP-OFF'),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.primaryDeep.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < o.details.length; i++) ...[
                _AddrRow(
                  icon: Icons.location_on_rounded,
                  title: o.details[i].receiverName ?? 'Receiver ${i + 1}',
                  subtitle: o.details[i].dropoffAddress,
                ),
                if (i < o.details.length - 1) const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      o.distanceKm == null
                          ? '—'
                          : '${o.distanceKm!.toStringAsFixed(1)} ${tr('km')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      o.pickupMinutes == null
                          ? '—'
                          : '${o.pickupMinutes} ${tr('min')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr('Net driver earnings'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                o.earning == null ? '—' : Formatters.money(o.earning!),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDeep,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.monetization_on_outlined,
                color: AppColors.primaryDeep,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('Loyalty Point'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const _PtsBadge(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 18,
              color: AppColors.primaryDeep,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bagLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    tr('No cash collection · Keep upright'),
                    style:
                        const TextStyle(color: AppColors.grey500, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _agreed,
          onChanged: (v) => setState(() => _agreed = v ?? false),
          contentPadding: EdgeInsets.zero,
          activeColor: AppColors.primary,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text.rich(
            TextSpan(
              text: tr('I agree to the Driver '),
              style: const TextStyle(fontSize: 12, color: AppColors.grey700),
              children: [
                TextSpan(
                  text: tr('Terms & Conditions'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const TextSpan(text: ', Privacy Policy, and Disclaimer.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.busy ? null : widget.onDecline,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(tr('Decline')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                label: tr('Accept delivery'),
                onPressed: (!_agreed || widget.busy) ? null : widget.onAccept,
                isLoading: widget.busy,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PtsBadge extends StatelessWidget {
  const _PtsBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        '+50 pts',
        style: TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

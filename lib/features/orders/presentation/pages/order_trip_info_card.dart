part of 'order_trip_page.dart';

String _preferenceLabel(String? code) => switch (code) {
      'ring_the_bell' => tr('Ring the bell'),
      'dont_knock_on_the_door' => tr('Don’t ring or knock'),
      'call_on_arrival' => tr('Call on arrival'),
      'leave' => tr('Leave at the door'),
      'leave_at_reception' => tr('Leave at reception'),
      _ => code ?? '',
    };

IconData _preferenceIcon(String? code) => switch (code) {
      'ring_the_bell' => Icons.notifications_active_rounded,
      'dont_knock_on_the_door' => Icons.notifications_off_rounded,
      'call_on_arrival' => Icons.call_rounded,
      _ => Icons.door_front_door_rounded,
    };

/// Who hands the driver the cash, or null when there's nothing to collect.
String? _cashPayerName(DriverOrder o) {
  if (o.paidOnline) return null;
  if (!o.receiverPays) {
    final s = o.pickupStop;
    return s?.senderName ?? s?.storeName ?? tr('Sender');
  }
  for (final d in o.details) {
    if (d.collectPayment) return d.receiverName ?? tr('Receiver');
  }
  return o.details.isEmpty ? tr('Receiver') : o.details.last.receiverName;
}

/// Everything the customer entered that the driver needs at this stop.
class _OrderInfoCard extends StatelessWidget {
  const _OrderInfoCard({required this.order, this.stop});

  final DriverOrder order;
  final TripStop? stop;

  @override
  Widget build(BuildContext context) {
    final s = stop;
    final detail = s == null || s.detailIds.isEmpty
        ? order.pickupStop
        : order.details.firstWhere(
            (d) => d.id == s.detailIds.first,
            orElse: () => order.pickupStop ?? order.details.first,
          );
    final payerName = _cashPayerName(order);
    // Goods value: this drop-off's, or the whole order's before pickup.
    final goods = s != null && !s.isPickup
        ? s.collectAmount
        : order.dropoffs.fold<double>(0, (sum, d) => sum + d.collectAmount);
    final amount = order.cashToCollect ?? order.total;
    final notes = <String>{
      if (s?.notes?.trim().isNotEmpty ?? false) s!.notes!.trim(),
      if (s == null || s.isPickup)
        if (detail?.pickupNotes?.trim().isNotEmpty ?? false)
          detail!.pickupNotes!.trim(),
      if (s == null || !s.isPickup)
        if (detail?.dropoffNotes?.trim().isNotEmpty ?? false)
          detail!.dropoffNotes!.trim(),
    };
    final preference = s != null && !s.isPickup
        ? s.deliveryPreference
        : detail?.deliveryPreference;
    final place = [
      if (s?.buildingName?.trim().isNotEmpty ?? false)
        '${tr('Building')}: ${s!.buildingName!.trim()}',
      if (s?.apartmentNumber?.trim().isNotEmpty ?? false)
        '${tr('Apartment')}: ${s!.apartmentNumber!.trim()}',
    ].join(' · ');

    Widget row(IconData icon, String label, String value, {Color? color}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color ?? AppColors.primaryDeep),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.grey500,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: color ?? AppColors.grey800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Order details'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          row(
            order.paidOnline
                ? Icons.credit_card_rounded
                : Icons.payments_rounded,
            tr('Payment'),
            order.paidOnline
                ? (goods > 0
                    ? tr('Shipping paid online')
                    : tr('Paid online · Nothing to collect'))
                : '${tr('Cash')} · ${amount == null ? '' : Formatters.money(amount)}',
            color: order.paidOnline ? AppColors.primaryDeep : AppColors.warning,
          ),
          if (goods > 0)
            row(
              Icons.shopping_bag_rounded,
              tr('Goods value to collect'),
              Formatters.money(goods),
              color: AppColors.warning,
            ),
          if (payerName != null)
            row(
              Icons.person_rounded,
              tr('Who pays'),
              '${order.receiverPays ? tr('Receiver') : tr('Sender')} · $payerName',
              color: AppColors.warning,
            ),
          if (place.isNotEmpty)
            row(Icons.apartment_rounded, tr('Address details'), place),
          if (preference?.isNotEmpty ?? false)
            row(
              _preferenceIcon(preference),
              tr('Delivery instructions'),
              _preferenceLabel(preference),
            ),
          if (detail?.insideThePackage?.trim().isNotEmpty ?? false)
            row(
              Icons.inventory_2_rounded,
              tr('Inside the package'),
              [
                detail!.insideThePackage!.trim(),
                if (detail.packageSize?.trim().isNotEmpty ?? false)
                  detail.packageSize!.trim(),
              ].join(' · '),
            ),
          for (final n in notes)
            row(Icons.sticky_note_2_rounded, tr('Customer notes'), n),
        ],
      ),
    );
  }
}

/// Reminder to take the cash from the person who pays, on arrival there.
Future<void> _showCollectCashAlert(
  BuildContext context,
  DriverOrder order,
  TripStop stop,
) async {
  final shippingHere = !order.paidOnline &&
      (stop.isPickup
          ? !order.receiverPays && stop.index == 1
          : order.receiverPays && stop.collectPayment);
  final shipping = shippingHere ? (order.cashToCollect ?? order.total ?? 0) : 0;
  final goods = stop.isPickup ? 0 : stop.collectAmount;
  final amount = shipping + goods;
  if (amount <= 0) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(
        Icons.payments_rounded,
        color: AppColors.warning,
        size: 40,
      ),
      title: Text(tr('Collect the payment')),
      content: Text(
        '${tr('Take')} ${Formatters.money(amount)} '
        '${tr('in cash from')} ${stop.name}.'
        '${goods > 0 && shipping > 0 ? '\n${tr('Shipping')}: ${Formatters.money(shipping)} · ${tr('Goods')}: ${Formatters.money(goods)}' : ''}',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr('Got it')),
        ),
      ],
    ),
  );
}

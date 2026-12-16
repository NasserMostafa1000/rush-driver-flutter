part of 'orders_list_cards.dart';

class OrdersCompletedCard extends StatelessWidget {
  const OrdersCompletedCard({super.key, required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final time = order.orderedAt;
    final km = order.distanceKm == null
        ? ''
        : ' · ${l10n.ordersDistanceKm(order.distanceKm!.toStringAsFixed(1))}';
    final clock = time == null
        ? ''
        : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 6, 20, 6),
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '#${order.id}${clock.isEmpty ? '' : ' · $clock'}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.grey700,
                ),
              ),
              const Spacer(),
              Text(
                order.earning == null ? '—' : Formatters.money(order.earning!),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            order.routeSummary,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  order.receiverCount > 1
                      ? '${l10n.ordersReceiversCount(order.receiverCount)}$km'
                      : '${order.receiverLabels.isEmpty ? '—' : order.receiverLabels.first}$km',
                  style: const TextStyle(color: AppColors.grey500, fontSize: 13),
                ),
              ),
              const Icon(Icons.check_circle, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                l10n.ordersDelivered,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

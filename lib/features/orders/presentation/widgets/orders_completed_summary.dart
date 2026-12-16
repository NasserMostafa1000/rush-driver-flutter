part of 'orders_list_cards.dart';

class OrdersCompletedSummary extends StatelessWidget {
  const OrdersCompletedSummary({super.key, required this.orders});

  final List<DriverOrder> orders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = orders.where((o) {
      final t = o.orderedAt;
      return t != null &&
          t.year == now.year &&
          t.month == now.month &&
          t.day == now.day;
    }).toList();
    final earn = today.fold<double>(0, (s, o) => s + (o.earning ?? 0));

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  '${today.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 28,
                    color: AppColors.primaryDeep,
                  ),
                ),
                Text(
                  l10n.ordersCompletedToday,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey700,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 44, color: AppColors.primaryTint),
          Expanded(
            child: Column(
              children: [
                Text(
                  Formatters.money(earn),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    color: AppColors.primaryDeep,
                  ),
                ),
                Text(
                  l10n.ordersTodayNetEarnings,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

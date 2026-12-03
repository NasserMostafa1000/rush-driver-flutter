part of 'orders_list_cards.dart';

class OrdersCancelledCard extends StatelessWidget {
  const OrdersCancelledCard({super.key, required this.order});

  final DriverOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final time = order.orderedAt;
    final when = time == null
        ? ''
        : '${time.day} ${_month(l10n, time.month)}, '
            '${time.hour.toString().padLeft(2, '0')}:'
            '${time.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '#${order.id}${when.isEmpty ? '' : ' · $when'}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                order.earning == null
                    ? Formatters.money(0)
                    : Formatters.money(order.earning!),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _Pill(
            label: l10n.ordersCancelled,
            color: const Color(0xFFFEE2E2),
            textColor: const Color(0xFFB91C1C),
          ),
          const SizedBox(height: 8),
          Text(
            order.routeSummary,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.ordersCancelledBeforePickup,
            style: const TextStyle(color: AppColors.grey500, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.cancel_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    (order.cancellationReason?.trim().isNotEmpty ?? false)
                        ? l10n.ordersCancelledReasonNoPayout(
                            order.cancellationReason!.trim(),
                          )
                        : l10n.ordersCancelledNoPayout,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _month(AppLocalizations l10n, int m) => [
        l10n.monthJanShort,
        l10n.monthFebShort,
        l10n.monthMarShort,
        l10n.monthAprShort,
        l10n.monthMayShort,
        l10n.monthJunShort,
        l10n.monthJulShort,
        l10n.monthAugShort,
        l10n.monthSepShort,
        l10n.monthOctShort,
        l10n.monthNovShort,
        l10n.monthDecShort,
      ][m - 1];
}

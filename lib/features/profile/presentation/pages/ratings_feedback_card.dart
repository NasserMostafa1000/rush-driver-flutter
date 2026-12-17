part of 'ratings_feedback_page.dart';

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.item});
  final RatingFeedbackItem item;

  @override
  Widget build(BuildContext context) {
    final when = item.createdAt == null ? '' : _relativeDay(item.createdAt!);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.grey200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A244700),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    item.customerName,
                    if (when.isNotEmpty) when,
                  ].join(' · '),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < item.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (item.comment != null && item.comment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.comment!,
              style: const TextStyle(
                color: AppColors.grey700,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            '#${item.orderId}${item.verifiedDelivery ? ' · Verified delivery' : ''}',
            style: const TextStyle(
              color: AppColors.grey500,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _relativeDay(DateTime at) {
    final now = DateTime.now();
    final startToday = DateTime(now.year, now.month, now.day);
    final startAt = DateTime(at.year, at.month, at.day);
    if (startAt == startToday) return tr('Today');
    if (startAt == startToday.subtract(const Duration(days: 1))) {
      return tr('Yesterday');
    }
    return DateFormat('d MMM').format(at);
  }
}

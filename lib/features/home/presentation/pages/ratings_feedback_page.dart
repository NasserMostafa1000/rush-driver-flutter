import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/ratings_feedback_provider.dart';
import '../widgets/profile_subpage_header.dart';

part 'ratings_feedback_card.dart';

/// Figma "Ratings & feedback" — GET /driver/ratings (from customer order rates).
class RatingsFeedbackPage extends ConsumerWidget {
  const RatingsFeedbackPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ratingsFeedbackProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: ProfileSubpageHeader(title: tr('Ratings & feedback')),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (data) {
                  final maxBucket = data.distribution.fold<int>(
                    1,
                    (m, b) => b.count > m ? b.count : m,
                  );
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(ratingsFeedbackProvider);
                      await ref.read(ratingsFeedbackProvider.future);
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                      children: [
                        Container(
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
                          child: Row(
                            children: [
                              SizedBox(
                                width: 100,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data.average == null
                                          ? '—'
                                          : data.average!.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 49,
                                        height: 1.2,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.grey900,
                                      ),
                                    ),
                                    Row(
                                      children: List.generate(5, (i) {
                                        final filled = data.average != null &&
                                            i < data.average!.round();
                                        return Icon(
                                          filled
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          color: const Color(0xFF65A30D),
                                          size: 16,
                                        );
                                      }),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${data.count} rating${data.count == 1 ? "" : "s"}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.grey500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  children: data.distribution.map((b) {
                                    final w = b.count / maxBucket;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            '${b.stars}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppColors.grey500,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                              child: LinearProgressIndicator(
                                                value: w,
                                                minHeight: 6,
                                                backgroundColor:
                                                    AppColors.primarySoft,
                                                color: const Color(0xFF65A30D),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          SizedBox(
                                            width: 23,
                                            child: Text(
                                              '${b.count}',
                                              style: const TextStyle(
                                                fontSize: 9,
                                                color: AppColors.grey500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (data.appreciation.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            tr('What customers appreciate'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: data.appreciation
                                .map(
                                  (t) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${t.label} · ${t.count}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDeep,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Text(
                          tr('Recent feedback'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (data.recent.isEmpty)
                          Text(
                            tr('No customer ratings yet. Completed deliveries will show here.'),
                            style: const TextStyle(
                              color: AppColors.grey500,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else
                          ...data.recent.map((f) => _FeedbackCard(item: f)),
                        if (data.tip != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline_rounded,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    data.tip!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryDeep,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Text(
                          tr('Ratings reflect customer feedback, not cancelled orders.'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.grey500,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

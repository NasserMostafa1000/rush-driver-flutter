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
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottom),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.grey200),
                          ),
                          child: Column(
                            children: [
                              Text(
                                data.average == null
                                    ? '—'
                                    : data.average!.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryDeep,
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (i) {
                                  final filled = data.average != null &&
                                      i < data.average!.round();
                                  return Icon(
                                    filled
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: AppColors.primary,
                                    size: 22,
                                  );
                                }),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${data.count} rating${data.count == 1 ? '' : 's'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.grey600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ...data.distribution.map((b) {
                                final w = b.count / maxBucket;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 18,
                                        child: Text(
                                          '${b.stars}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            value: w,
                                            minHeight: 8,
                                            backgroundColor:
                                                AppColors.primarySoft,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        width: 28,
                                        child: Text(
                                          '${b.count}',
                                          textAlign: TextAlign.end,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.grey600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        if (data.appreciation.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            tr('What customers appreciate'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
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
                                        fontWeight: FontWeight.w800,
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
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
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

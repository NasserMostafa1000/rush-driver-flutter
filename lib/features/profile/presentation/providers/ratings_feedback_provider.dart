import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/localization/tr.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/entities/driver_ratings_feedback.dart';

export '../../domain/entities/driver_ratings_feedback.dart';

final ratingsFeedbackProvider =
    FutureProvider.autoDispose<DriverRatingsFeedback>((ref) async {
  keepSmartAlive(ref);

  if (EnvConfig.useMock) {
    return DriverRatingsFeedback(
      average: 4.9,
      count: 128,
      distribution: [
        const RatingBucket(stars: 5, count: 118),
        const RatingBucket(stars: 4, count: 7),
        const RatingBucket(stars: 3, count: 2),
        const RatingBucket(stars: 2, count: 1),
        const RatingBucket(stars: 1, count: 0),
      ],
      appreciation: [
        AppreciationTag(label: tr('Friendly'), count: 94),
        AppreciationTag(label: tr('On time'), count: 88),
        AppreciationTag(label: tr('Careful'), count: 76),
      ],
      recent: [
        RatingFeedbackItem(
          orderId: 'RS-2048',
          customerName: 'Mariam H.',
          rating: 5,
          comment:
              'Quick delivery and the bag arrived in perfect condition. Thank you!',
          createdAt: DateTime.now(),
        ),
        RatingFeedbackItem(
          orderId: 'RS-1990',
          customerName: 'Youssef A.',
          rating: 5,
          comment: 'Polite and easy to reach. Great service.',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
      tip:
          'Helpful tip: send an arrival message before ringing the bell. A recent customer asked for a heads-up.',
    );
  }

  return ref.watch(profileRepositoryProvider).ratingsFeedback();
});

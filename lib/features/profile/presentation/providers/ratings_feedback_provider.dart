import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';

class RatingBucket {
  const RatingBucket({required this.stars, required this.count});
  final int stars;
  final int count;
}

class AppreciationTag {
  const AppreciationTag({required this.label, required this.count});
  final String label;
  final int count;
}

class RatingFeedbackItem {
  const RatingFeedbackItem({
    required this.orderId,
    required this.customerName,
    required this.rating,
    this.comment,
    this.createdAt,
    this.verifiedDelivery = true,
  });

  final String orderId;
  final String customerName;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final bool verifiedDelivery;
}

class DriverRatingsFeedback {
  DriverRatingsFeedback({
    this.average,
    required this.count,
    required this.distribution,
    required this.appreciation,
    required this.recent,
    this.tip,
  });

  final double? average;
  final int count;
  final List<RatingBucket> distribution;
  final List<AppreciationTag> appreciation;
  final List<RatingFeedbackItem> recent;
  final String? tip;
}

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

  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>(ApiConstants.driverRatings);
  final data = ApiResponse.requireOk(res);
  final ratings = Json.asMap(data['ratings'] ?? data);

  return DriverRatingsFeedback(
    average: ratings['average'] == null ? null : Json.toDouble(ratings['average']),
    count: Json.toInt(ratings['count'] ?? 0),
    distribution: Json.asList(ratings['distribution']).map((raw) {
      final m = Json.asMap(raw);
      return RatingBucket(
        stars: Json.toInt(m['stars'] ?? 0),
        count: Json.toInt(m['count'] ?? 0),
      );
    }).toList(),
    appreciation: Json.asList(ratings['appreciation']).map((raw) {
      final m = Json.asMap(raw);
      return AppreciationTag(
        label: (m['label'] ?? '').toString(),
        count: Json.toInt(m['count'] ?? 0),
      );
    }).toList(),
    recent: Json.asList(ratings['recent']).map((raw) {
      final m = Json.asMap(raw);
      return RatingFeedbackItem(
        orderId: (m['order_id'] ?? '').toString(),
        customerName: (m['customer_name'] ?? tr('Customer')).toString(),
        rating: Json.toInt(m['rating'] ?? 0),
        comment: Json.toStringOrNull(m['comment']),
        createdAt:
            DateTime.tryParse((m['created_at'] ?? '').toString())?.toLocal(),
        verifiedDelivery: m['verified_delivery'] != false,
      );
    }).toList(),
    tip: Json.toStringOrNull(ratings['tip']),
  );
});

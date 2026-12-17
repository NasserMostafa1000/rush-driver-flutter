import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_ratings_feedback.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(dioProvider)),
);

class ProfileRepository {
  const ProfileRepository(this._dio);

  final Dio _dio;

  Future<DriverRatingsFeedback> ratingsFeedback() async {
    final res =
        await _dio.get<Map<String, dynamic>>(ApiConstants.driverRatings);
    final data = ApiResponse.requireOk(res);
    final ratings = Json.asMap(data['ratings'] ?? data);

    return DriverRatingsFeedback(
      average:
          ratings['average'] == null ? null : Json.toDouble(ratings['average']),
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
  }
}

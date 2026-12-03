import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/app_user.dart';

/// JSON mapping for [AppUser] (Rush-Backend `user` payload).
abstract final class AppUserModel {
  static AppUser fromJson(Map<String, dynamic> json) {
    final loyalty = Json.asMap(json['loyalty']);
    return AppUser(
      id: (json['id'] ?? json['public_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: Json.toStringOrNull(json['email']),
      userType: UserType.driver,
      language: (json['preferred_language'] ?? 'en').toString(),
      loyaltyPoints: Json.toInt(
        json['loyalty_points'] ?? loyalty['balance'],
      ),
      aedPerPoint: Json.toDouble(loyalty['aed_per_point'], 0.1),
      inviteCode: Json.toStringOrNull(json['invite_code']),
      profileImageUrl: Json.toStringOrNull(json['profile_image_url']),
    );
  }

  static Map<String, dynamic> toJson(AppUser user) => {
        'id': user.id,
        'name': user.name,
        'phone': user.phone,
        'email': user.email,
        'user_type': user.userType.name,
        'preferred_language': user.language,
        'loyalty_points': user.loyaltyPoints,
        'loyalty': {'aed_per_point': user.aedPerPoint},
        'invite_code': user.inviteCode,
        'profile_image_url': user.profileImageUrl,
      };
}

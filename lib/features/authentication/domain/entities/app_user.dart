import 'package:equatable/equatable.dart';

/// Driver account role on Rush-Backend (`user_type`).
enum UserType { driver }

/// Authenticated Rush driver.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.userType = UserType.driver,
    this.language = 'en',
    this.loyaltyPoints = 0,
    this.aedPerPoint = 0.1,
    this.inviteCode,
    this.profileImageUrl,
  });

  final String id;
  final String name;
  final String phone;
  final String? email;
  final UserType userType;
  final String language;
  final int loyaltyPoints;

  /// AED value of one loyalty point (from backend `/loyalty` / `user.loyalty`).
  final double aedPerPoint;
  final String? inviteCode;
  final String? profileImageUrl;

  double get loyaltyValue => loyaltyPoints * aedPerPoint;

  AppUser copyWith({
    String? name,
    String? phone,
    String? email,
    String? language,
    int? loyaltyPoints,
    double? aedPerPoint,
    String? inviteCode,
    String? profileImageUrl,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      userType: userType,
      language: language ?? this.language,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      aedPerPoint: aedPerPoint ?? this.aedPerPoint,
      inviteCode: inviteCode ?? this.inviteCode,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        userType,
        language,
        loyaltyPoints,
        aedPerPoint,
        inviteCode,
        profileImageUrl,
      ];
}

/// Result of login / register.
class AuthSession extends Equatable {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;

  @override
  List<Object?> get props => [token, user];
}

/// Supported sign-in providers (backend `login_provider_name`).
enum AuthProvider { phone, google, apple }

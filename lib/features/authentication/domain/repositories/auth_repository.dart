import 'dart:io';

import '../../../../core/utils/typedefs.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// `POST /auth/login`
  ResultFuture<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
  });

  /// `POST /auth/phone/check` — true when this phone already has an account.
  ResultFuture<bool> phoneExists({
    required String phone,
    String? userType,
  });

  /// `POST /auth/register` — always registers as [UserType.driver].
  ResultFuture<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? preferredLanguage,
  });

  /// `GET /auth/me`
  ResultFuture<AppUser> me();

  /// `PATCH /auth/language` — keeps push notifications in the right locale.
  ResultFuture<AppUser> updateLanguage(String preferredLanguage);

  /// `PATCH|POST /auth/profile` — name / email / phone / photo.
  ResultFuture<AppUser> updateProfile({
    String? name,
    String? email,
    String? phone,
    File? profileImage,
  });

  /// `POST /auth/logout`
  ResultVoid logout();
}

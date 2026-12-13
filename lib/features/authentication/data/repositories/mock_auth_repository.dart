import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// In-memory [AuthRepository] when `USE_MOCK=true`.
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  static const AppUser _demoUser = AppUser(
    id: 'DRV-DEMO01',
    name: 'Rush Captain',
    phone: '+971501234567',
    email: 'captain@rush.ae',
    loyaltyPoints: 1765,
    aedPerPoint: 0.1,
    inviteCode: 'RUSH-CAPTAIN',
  );

  static String _digits(String phone) =>
      phone.replaceAll(RegExp(r'[^0-9]'), '');

  @override
  ResultFuture<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return Right(
      AuthSession(
        token: 'mock-driver-token',
        user: phone == null ? _demoUser : _demoUser.copyWith(phone: phone),
      ),
    );
  }

  @override
  ResultFuture<bool> phoneExists({
    required String phone,
    String? userType,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    // Demo captain only — any other number must create an account.
    final exists = _digits(phone) == _digits(_demoUser.phone);
    return Right(exists);
  }

  @override
  ResultFuture<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? preferredLanguage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return Right(
      AuthSession(
        token: 'mock-driver-token',
        user: AppUser(
          id: 'DRV-NEW001',
          name: name,
          phone: phone ?? '',
          language: preferredLanguage ?? 'en',
        ),
      ),
    );
  }

  @override
  ResultFuture<AppUser> me() async => const Right(_demoUser);

  @override
  ResultFuture<AppUser> updateLanguage(String preferredLanguage) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return Right(_demoUser.copyWith(language: preferredLanguage));
  }

  @override
  ResultFuture<AppUser> updateProfile({
    String? name,
    String? email,
    String? phone,
    File? profileImage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return Right(
      _demoUser.copyWith(
        name: name ?? _demoUser.name,
        email: email ?? _demoUser.email,
        phone: phone ?? _demoUser.phone,
        profileImageUrl: profileImage != null
            ? 'file://${profileImage.path}'
            : _demoUser.profileImageUrl,
      ),
    );
  }

  @override
  ResultVoid logout() async => const Right(null);
}

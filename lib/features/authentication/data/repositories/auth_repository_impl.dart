import 'dart:io';

import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  ResultFuture<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
  }) {
    return ResultMapper.guard(
      () => _remote.login(
        provider: provider,
        phone: phone,
        socialToken: socialToken,
        otpToken: otpToken,
        userType: userType,
      ),
    );
  }

  @override
  ResultFuture<bool> phoneExists({
    required String phone,
    String? userType,
  }) {
    return ResultMapper.guard(
      () => _remote.phoneExists(phone: phone, userType: userType),
    );
  }

  @override
  ResultFuture<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? preferredLanguage,
  }) {
    return ResultMapper.guard(
      () => _remote.register(
        provider: provider,
        name: name,
        phone: phone,
        socialToken: socialToken,
        otpToken: otpToken,
        preferredLanguage: preferredLanguage,
      ),
    );
  }

  @override
  ResultFuture<AppUser> me() => ResultMapper.guard(_remote.me);

  @override
  ResultFuture<AppUser> updateLanguage(String preferredLanguage) =>
      ResultMapper.guard(() => _remote.updateLanguage(preferredLanguage));

  @override
  ResultFuture<AppUser> updateProfile({
    String? name,
    String? email,
    String? phone,
    File? profileImage,
  }) {
    return ResultMapper.guard(
      () => _remote.updateProfile(
        name: name,
        email: email,
        phone: phone,
        profileImage: profileImage,
      ),
    );
  }

  @override
  ResultVoid logout() => ResultMapper.guard(_remote.logout);
}

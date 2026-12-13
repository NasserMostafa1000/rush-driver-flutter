import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

/// Talks to Rush-Backend `/auth/*`.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {
        'login_provider_name': provider.name,
        if (phone != null) 'phone': phone,
        if (socialToken != null) 'token': socialToken,
        if (otpToken != null) 'otp_token': otpToken,
        if (userType != null) 'user_type': userType,
      },
    );
    return _session(ApiResponse.requireOk(res));
  }

  Future<bool> phoneExists({
    required String phone,
    String? userType,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.phoneCheck,
      data: {
        'phone': phone,
        if (userType != null) 'user_type': userType,
      },
    );
    final data = ApiResponse.requireOk(res);
    return data['exists'] == true;
  }

  Future<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? preferredLanguage,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.register,
      data: {
        'login_provider_name': provider.name,
        'name': name,
        'user_type': UserType.driver.name,
        if (phone != null) 'phone': phone,
        if (socialToken != null) 'token': socialToken,
        if (otpToken != null) 'otp_token': otpToken,
        if (preferredLanguage != null) 'preferred_language': preferredLanguage,
      },
    );
    return _session(ApiResponse.requireOk(res));
  }

  Future<AppUser> me() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiConstants.me);
    final data = ApiResponse.requireOk(res);
    return AppUserModel.fromJson(Json.asMap(data['user'] ?? data));
  }

  Future<AppUser> updateLanguage(String preferredLanguage) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.language,
      data: {'preferred_language': preferredLanguage},
    );
    final data = ApiResponse.requireOk(res);
    return AppUserModel.fromJson(Json.asMap(data['user'] ?? data));
  }

  Future<AppUser> updateProfile({
    String? name,
    String? email,
    String? phone,
    File? profileImage,
  }) async {
    final map = <String, dynamic>{
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
    };
    if (profileImage != null) {
      map['profile_image'] = await MultipartFile.fromFile(
        profileImage.path,
        filename: profileImage.uri.pathSegments.last,
      );
    }
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.profile,
      data: FormData.fromMap(map),
    );
    final data = ApiResponse.requireOk(res);
    return AppUserModel.fromJson(Json.asMap(data['user'] ?? data));
  }

  Future<void> logout() async {
    final res = await _dio.post<Map<String, dynamic>>(ApiConstants.logout);
    ApiResponse.requireOk(res);
  }

  AuthSession _session(Map<String, dynamic> body) {
    final token = (body['token'] ?? '').toString();
    if (token.isEmpty) {
      throw const ServerException(message: 'Missing auth token from server');
    }
    return AuthSession(
      token: token,
      user: AppUserModel.fromJson(Json.asMap(body['user'])),
    );
  }
}

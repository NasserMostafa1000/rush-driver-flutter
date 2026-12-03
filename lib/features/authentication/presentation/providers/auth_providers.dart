import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/access_token_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/models/app_user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (EnvConfig.useMock) return const MockAuthRepository();
  return AuthRepositoryImpl(AuthRemoteDataSource(ref.watch(dioProvider)));
});

enum AuthStatus { unauthenticated, authenticated }

class AuthState {
  const AuthState({required this.status, this.user});

  final AuthStatus status;
  final AppUser? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.remove(StorageKeys.guestMode);

    final token = ref.read(accessTokenProvider);
    final rawUser = prefs.getString(StorageKeys.userJson);

    if (token != null && rawUser != null) {
      try {
        final user = AppUserModel.fromJson(
          jsonDecode(rawUser) as Map<String, dynamic>,
        );
        return AuthState(status: AuthStatus.authenticated, user: user);
      } catch (_) {
        // Corrupt cache.
      }
    }
    return const AuthState(status: AuthStatus.unauthenticated);
  }

  void signIn(AuthSession session) {
    final prefs = ref.read(sharedPreferencesProvider);
    ref.read(accessTokenProvider.notifier).set(session.token);
    prefs
      ..setString(
        StorageKeys.userJson,
        jsonEncode(AppUserModel.toJson(session.user)),
      )
      ..remove(StorageKeys.guestMode);
    state = AuthState(status: AuthStatus.authenticated, user: session.user);

    final lang = session.user.language;
    if (lang == 'ar' || lang == 'en') {
      // Fire-and-forget locale sync.
      ref.read(localeProvider.notifier).setLocale(Locale(lang));
    }
  }

  void updateCachedUser(AppUser user) {
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(StorageKeys.userJson, jsonEncode(AppUserModel.toJson(user)));
    if (state.isAuthenticated) {
      state = AuthState(status: AuthStatus.authenticated, user: user);
    }
  }

  /// Refresh session user from `GET /auth/me` (loyalty balance, invite code…).
  Future<AppUser?> refreshMe() async {
    if (!state.isAuthenticated) return null;
    final result = await ref.read(authRepositoryProvider).me();
    return result.fold((_) => state.user, (user) {
      updateCachedUser(user);
      return user;
    });
  }

  Future<void> signOut() async {
    if (state.isAuthenticated) {
      await ref.read(pushNotificationServiceProvider).unregisterCurrentToken();
      await ref.read(authRepositoryProvider).logout();
    }
    ref.read(accessTokenProvider.notifier).set(null);
    ref.read(sharedPreferencesProvider).remove(StorageKeys.userJson);
    ref.read(sharedPreferencesProvider).remove(StorageKeys.guestMode);
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authControllerProvider).user,
);

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/services/storage_service.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';

final driverVehicleKindProvider = Provider<VehicleKind>((ref) {
  final raw = ref
      .watch(sharedPreferencesProvider)
      .getString(StorageKeys.driverVehicleKind);
  return switch (raw) {
    'motorcycle' => VehicleKind.motorcycle,
    _ => VehicleKind.car,
  };
});

/// Syncs locale locally + `PATCH /auth/language` for notification locale.
class AppLanguageController {
  AppLanguageController(this._ref);

  final Ref _ref;

  Future<String?> setLanguage(Locale locale) async {
    final code = locale.languageCode;
    // Apply UI locale immediately so bottom nav / screens rebuild in Arabic/English.
    await _ref.read(localeProvider.notifier).setLocale(Locale(code));
    // The inbox follows the app language right away (Accept-Language).
    _ref.invalidate(notificationsProvider);
    final result = await _ref
        .read(authRepositoryProvider)
        .updateLanguage(code);
    return result.fold(
      (failure) {
        // Keep the local UI language even if sync fails.
        return failure.message;
      },
      (user) {
        // Persist the language we actually applied (don't let a stale API
        // preferred_language flip the UI back).
        _ref.read(authControllerProvider.notifier).updateCachedUser(
              user.copyWith(language: code),
            );
        // Server now returns notifications in the new language.
        _ref.invalidate(notificationsProvider);
        return null;
      },
    );
  }

  Future<String?> toggle() async {
    final current = _ref.read(localeProvider).languageCode;
    final next = current == 'ar' ? const Locale('en') : const Locale('ar');
    return setLanguage(next);
  }
}

final appLanguageControllerProvider = Provider<AppLanguageController>((ref) {
  return AppLanguageController(ref);
});

/// Once per app start: pushes are written in the language saved on the
/// server, so make it match what the driver sees (a toggle whose sync
/// failed, or a login on another phone, can leave them different).
final languageSyncProvider = FutureProvider<void>((ref) async {
  final code = ref.read(localeProvider).languageCode;
  final res = await ref.read(authRepositoryProvider).updateLanguage(code);
  res.fold((_) {}, (user) {
    ref
        .read(authControllerProvider.notifier)
        .updateCachedUser(user.copyWith(language: code));
  });
});

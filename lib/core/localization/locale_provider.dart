import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';
import '../services/storage_service.dart';

final localeProvider = StateNotifierProvider<LocaleController, Locale>((ref) {
  return LocaleController(ref.watch(sharedPreferencesProvider));
});

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._prefs) : super(_readLocale(_prefs));

  final SharedPreferences _prefs;

  static Locale _readLocale(SharedPreferences prefs) {
    final code = prefs.getString(StorageKeys.localeCode);
    if (code == 'ar' || code == 'en') return Locale(code!);
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'ar' && locale.languageCode != 'en') return;
    if (state.languageCode == locale.languageCode) return;
    state = Locale(locale.languageCode);
    await _prefs.setString(StorageKeys.localeCode, locale.languageCode);
  }

  Future<void> toggle() async {
    final next =
        state.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
    await setLocale(next);
  }
}

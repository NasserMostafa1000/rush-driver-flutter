import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The identity recovery request this phone is waiting on. Kept on disk so the
/// "under review" screen survives closing the app or restarting the phone.
class PendingRecovery {
  const PendingRecovery({
    required this.id,
    required this.token,
    required this.newPhone,
  });

  final int id;
  final String token;
  final String newPhone;

  static const _key = 'pending_account_recovery';

  static PendingRecovery? read(SharedPreferences prefs) {
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return PendingRecovery(
        id: (m['id'] as num).toInt(),
        token: m['token'] as String,
        newPhone: m['new_phone'] as String? ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save(SharedPreferences prefs) => prefs.setString(
        _key,
        jsonEncode({'id': id, 'token': token, 'new_phone': newPhone}),
      );

  static Future<void> clear(SharedPreferences prefs) => prefs.remove(_key);
}

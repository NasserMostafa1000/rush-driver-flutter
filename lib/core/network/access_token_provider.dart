import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/storage_keys.dart';
import '../services/storage_service.dart';

/// Holds the current Bearer token. Auth writes; [AuthInterceptor] reads.
class AccessTokenNotifier extends Notifier<String?> {
  @override
  String? build() {
    return ref.read(sharedPreferencesProvider).getString(StorageKeys.accessToken);
  }

  void set(String? token) {
    state = token;
    final prefs = ref.read(sharedPreferencesProvider);
    if (token == null) {
      prefs.remove(StorageKeys.accessToken);
    } else {
      prefs.setString(StorageKeys.accessToken, token);
    }
  }
}

final accessTokenProvider =
    NotifierProvider<AccessTokenNotifier, String?>(AccessTokenNotifier.new);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'Override sharedPreferencesProvider in main() after getInstance().',
  );
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(
    prefs: ref.watch(sharedPreferencesProvider),
    secure: ref.watch(secureStorageProvider),
  );
});

/// Thin wrapper over SharedPreferences + SecureStorage.
class StorageService {
  StorageService({
    required SharedPreferences prefs,
    required FlutterSecureStorage secure,
  })  : _prefs = prefs,
        _secure = secure;

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  Future<String?> getString(String key) async => _prefs.getString(key);

  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<bool> remove(String key) => _prefs.remove(key);

  Future<String?> getSecure(String key) => _secure.read(key: key);

  Future<void> setSecure(String key, String value) =>
      _secure.write(key: key, value: value);

  Future<void> deleteSecure(String key) => _secure.delete(key: key);
}

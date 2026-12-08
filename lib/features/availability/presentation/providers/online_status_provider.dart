import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/localization/api_messages.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/datasources/driver_online_remote_data_source.dart';
import '../../data/repositories/driver_online_repository_impl.dart';
import '../../data/repositories/mock_driver_online_repository.dart';
import '../../domain/repositories/driver_online_repository.dart';

final driverOnlineRepositoryProvider = Provider<DriverOnlineRepository>((ref) {
  if (EnvConfig.useMock) return const MockDriverOnlineRepository();
  return DriverOnlineRepositoryImpl(
    DriverOnlineRemoteDataSource(ref.watch(dioProvider)),
  );
});

class OnlineStatusController extends Notifier<bool> {
  @override
  bool build() {
    return ref.read(sharedPreferencesProvider).getBool(StorageKeys.isOnline) ??
        false;
  }

  /// Adopt what the server already says, without another request.
  void sync(bool online) {
    if (state == online) return;
    state = online;
    ref.read(sharedPreferencesProvider).setBool(StorageKeys.isOnline, online);
  }

  Future<String?> setOnline(bool value) async {
    double? lat;
    double? lng;
    if (value) {
      final pos = await _resolvePosition();
      if (pos == null) {
        return 'location_required';
      }
      lat = pos.latitude;
      lng = pos.longitude;
    }

    final result = await ref.read(driverOnlineRepositoryProvider).setOnline(
          isOnline: value,
          latitude: lat,
          longitude: lng,
        );
    return result.fold(
      (failure) => apiFailureText(code: failure.code, message: failure.message),
      (online) {
        state = online;
        ref
            .read(sharedPreferencesProvider)
            .setBool(StorageKeys.isOnline, online);
        return null;
      },
    );
  }

  /// Permission → current → last known. Debug builds fall back to Dubai Marina;
  /// a real driver is never placed somewhere they are not.
  Future<Position?> _resolvePosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        return _fallbackDubai();
      }
      final service = await Geolocator.isLocationServiceEnabled();
      if (!service) return _fallbackDubai();

      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 6),
          ),
        );
      } catch (_) {
        final last = await Geolocator.getLastKnownPosition();
        return last ?? _fallbackDubai();
      }
    } catch (_) {
      return _fallbackDubai();
    }
  }

  Position? _fallbackDubai() {
    if (!kDebugMode) return null;
    // Keeps H3 matching working on emulators without GPS injection.
    return Position(
      latitude: 25.0805,
      longitude: 55.1403,
      timestamp: DateTime.now(),
      accuracy: 50,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

final onlineStatusProvider =
    NotifierProvider<OnlineStatusController, bool>(OnlineStatusController.new);

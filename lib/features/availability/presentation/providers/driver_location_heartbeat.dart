import 'dart:async';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/dio_client.dart';
import 'online_status_provider.dart';

/// Sends precise GPS every ~5s while online or on a trip, also when the driver
/// switches to a navigation app. Customers see it on the tracking map.
final driverLocationHeartbeatProvider = Provider<void>((ref) {
  if (EnvConfig.useMock) return;

  StreamSubscription<Position>? sub;
  Timer? retry;
  DateTime? lastSent;
  var run = 0;

  Future<void> push(Position pos) async {
    // Upload every ~3 s: customers get a point every 4 s anyway, and this
    // cuts server load ~65%. The driver's own map still uses every GPS fix.
    final now = DateTime.now();
    if (lastSent != null &&
        now.difference(lastSent!) < const Duration(milliseconds: 2900)) {
      return;
    }
    lastSent = now;
    try {
      await ref.read(dioProvider).patch<Map<String, dynamic>>(
            ApiConstants.driverLocation,
            data: {
              'latitude': pos.latitude,
              'longitude': pos.longitude,
            },
            options: Options(validateStatus: (s) => s != null && s < 500),
          );
    } catch (_) {
      // Best-effort; the next position retries.
    }
  }

  void stop() {
    run++;
    retry?.cancel();
    sub?.cancel();
    sub = null;
  }

  Future<void> start() async {
    stop();
    final current = run;
    void retryLater() {
      if (current != run) return;
      retry?.cancel();
      retry = Timer(const Duration(seconds: 10), start);
    }

    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (current != run) return;
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final l10n = lookupAppLocalizations(
        Locale(ref.read(localeProvider).languageCode),
      );
      sub = Geolocator.getPositionStream(locationSettings: _settings(l10n))
          .listen(push, onError: (_) => retryLater(), onDone: retryLater);
    } catch (_) {
      retryLater();
    }
  }

  ref.listen<bool>(
    onlineStatusProvider,
    (prev, next) {
      if (next) {
        start();
      } else {
        stop();
      }
    },
    fireImmediately: true,
  );

  ref.onDispose(stop);
});

LocationSettings _settings(AppLocalizations l10n) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return AndroidSettings(
      accuracy: LocationAccuracy.best,
      intervalDuration: const Duration(seconds: 1),
      // Foreground service: Android stops background GPS without it.
      foregroundNotificationConfig: ForegroundNotificationConfig(
        notificationTitle: l10n.gpsNotificationTitle,
        notificationText: l10n.gpsNotificationText,
        notificationChannelName: 'Rush location',
        enableWakeLock: true,
        setOngoing: true,
      ),
    );
  }
  return AppleSettings(
    accuracy: LocationAccuracy.bestForNavigation,
    activityType: ActivityType.automotiveNavigation,
    pauseLocationUpdatesAutomatically: false,
    showBackgroundLocationIndicator: true,
    allowBackgroundLocationUpdates: true,
  );
}

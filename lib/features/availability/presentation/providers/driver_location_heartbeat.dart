import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import 'online_status_provider.dart';

/// While the captain is online, push GPS every ~8s (server broadcasts ≤1/4s).
/// Customers poll tracking; this keeps markers fresh without flooding.
final driverLocationHeartbeatProvider = Provider<void>((ref) {
  if (EnvConfig.useMock) return;

  Timer? timer;
  StreamSubscription<Position>? sub;
  DateTime? lastSent;

  Future<void> push(Position pos) async {
    final now = DateTime.now();
    if (lastSent != null &&
        now.difference(lastSent!) < const Duration(seconds: 7)) {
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
      // Best-effort; next tick retries.
    }
  }

  void stop() {
    timer?.cancel();
    timer = null;
    sub?.cancel();
    sub = null;
  }

  Future<void> start() async {
    stop();
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      sub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 25,
        ),
      ).listen(push);

      timer = Timer.periodic(const Duration(seconds: 8), (_) async {
        try {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 4),
            ),
          );
          await push(pos);
        } catch (_) {}
      });
    } catch (_) {}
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

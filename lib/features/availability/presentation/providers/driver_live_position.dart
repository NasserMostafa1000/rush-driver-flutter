import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// The driver's own GPS position, live, for every in-app map.
///
/// Emits the last known fix first (instant), then every new fix (~1 s).
final driverLivePositionProvider =
    StreamProvider.autoDispose<LatLng>((ref) async* {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return;
  }
  final last = await Geolocator.getLastKnownPosition();
  if (last != null) yield LatLng(last.latitude, last.longitude);
  yield* Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 0,
    ),
  ).map((p) => LatLng(p.latitude, p.longitude));
});

/// Where the phone points, in degrees from north, straight from the compass
/// like Google Maps: the arrow turns as soon as the driver turns.
final driverHeadingProvider = StreamProvider.autoDispose<double>((ref) async* {
  final events = FlutterCompass.events;
  if (events == null) return;
  double? last;
  await for (final e in events) {
    final h = e.heading;
    if (h == null) continue;
    final deg = (h + 360) % 360;
    // Skip sub-2° jitter so the map is not rebuilt for nothing.
    if (last != null) {
      var d = (deg - last).abs();
      if (d > 180) d = 360 - d;
      if (d < 2) continue;
    }
    last = deg;
    yield deg;
  }
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// The driver's own GPS position, live, for every in-app map.
///
/// Emits the last known fix first (instant), then every move of ~5 m.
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
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    ),
  ).map((p) => LatLng(p.latitude, p.longitude));
});

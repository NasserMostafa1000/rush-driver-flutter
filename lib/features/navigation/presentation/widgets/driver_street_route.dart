import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/localization/tr.dart';
import '../../../../shared/widgets/map_marker_icons.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../data/datasources/routes_service.dart';

/// The driver's own vehicle on every map: car or motorcycle from his profile.
final driverMarkerKindProvider = Provider<MapMarkerKind>((ref) {
  return ref.watch(driverVehicleKindProvider) == VehicleKind.motorcycle
      ? MapMarkerKind.motorcycle
      : MapMarkerKind.car;
});

/// Street route points for "fromLat,fromLng>toLat,toLng" (null = unavailable).
///
/// The origin in the key is rounded to ~100 m, so the route is fetched again
/// only after a real move, not on every GPS tick. Results stay cached briefly.
final _streetRouteProvider =
    FutureProvider.autoDispose.family<List<LatLng>?, String>((ref, key) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 3), link.close);
  ref.onDispose(timer.cancel);

  final ends = key.split('>');
  final a = ends.first.split(',').map(double.parse).toList();
  final b = ends.last.split(',').map(double.parse).toList();
  final route = await RoutesService.instance.route(
    LatLng(a[0], a[1]),
    LatLng(b[0], b[1]),
    twoWheeler: ref.read(driverVehicleKindProvider) == VehicleKind.motorcycle,
    languageCode: trLanguage,
  );
  return route?.points;
});

/// Line from the driver to [target] along the streets.
///
/// Falls back to a straight segment until (or unless) Google answers.
List<LatLng> driverStreetLine(WidgetRef ref, LatLng? me, LatLng? target) {
  if (me == null || target == null) return const [];
  final key = '${me.latitude.toStringAsFixed(3)},'
      '${me.longitude.toStringAsFixed(3)}>'
      '${target.latitude.toStringAsFixed(5)},'
      '${target.longitude.toStringAsFixed(5)}';
  final points = ref.watch(_streetRouteProvider(key)).valueOrNull;
  if (points == null || points.isEmpty) return [me, target];
  return [me, ...points];
}

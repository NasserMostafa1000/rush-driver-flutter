import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../../shared/widgets/rush_map.dart';
import '../../../availability/presentation/providers/driver_live_position.dart';
import '../../../navigation/presentation/widgets/driver_street_route.dart';
import '../../../orders/presentation/providers/driver_orders_providers.dart';

/// Live OSM map on home (no Figma fake grid).
class HomeMapPreview extends ConsumerStatefulWidget {
  const HomeMapPreview({super.key});

  @override
  ConsumerState<HomeMapPreview> createState() => _HomeMapPreviewState();
}

class _HomeMapPreviewState extends ConsumerState<HomeMapPreview> {
  LatLng _center = const LatLng(25.0805, 55.1403);

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final last = await Geolocator.getLastKnownPosition();
      if (last != null && mounted) {
        setState(() => _center = LatLng(last.latitude, last.longitude));
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (mounted) {
        setState(() => _center = LatLng(pos.latitude, pos.longitude));
      }
    } catch (_) {
      // Keep last known / Dubai fallback if GPS is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    // Live GPS: the car moves on the home map while the driver drives.
    final live = ref.watch(driverLivePositionProvider).valueOrNull;
    if (live != null) _center = live;
    final orders = ref.watch(homeOrdersProvider);
    final active = orders.active ?? orders.offer;
    final stop =
        active?.details.isNotEmpty == true ? active!.details.first : null;

    final markers = <RushMapMarker>[
      RushMapMarker(
        point: _center,
        icon: Icons.navigation_rounded,
        kind: ref.watch(driverMarkerKindProvider),
      ),
      if (stop?.pickupLat != null && stop?.pickupLng != null)
        RushMapMarker(
          point: LatLng(stop!.pickupLat!, stop.pickupLng!),
          icon: Icons.storefront_rounded,
          kind: active!.pickupIsStore
              ? MapMarkerKind.store
              : MapMarkerKind.person,
        ),
      if (stop?.dropoffLat != null && stop?.dropoffLng != null)
        RushMapMarker(
          point: LatLng(stop!.dropoffLat!, stop.dropoffLng!),
          icon: Icons.location_on_rounded,
          color: const Color(0xFF4F7005),
          kind: MapMarkerKind.person,
        ),
    ];

    // Street route to where the current order goes next (pickup or drop-off).
    final next = active?.nextStop;
    final target = next?.lat != null && next?.lng != null
        ? LatLng(next!.lat!, next.lng!)
        : (stop?.pickupLat != null && stop?.pickupLng != null
            ? LatLng(stop!.pickupLat!, stop.pickupLng!)
            : null);
    final route = active == null
        ? const <LatLng>[]
        : driverStreetLine(ref, live ?? _center, target);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: RushMap(
        heading: ref.watch(driverHeadingProvider).valueOrNull,
        center: _center,
        height: 130,
        markers: markers,
        route: route.length >= 2 ? route : const [],
        onRecenter: _locate,
        badge: stop == null ? null : 'Nearby · live map',
      ),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';

import '../../../core/localization/tr.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/map_marker_icons.dart';
import '../data/routes_service.dart';

/// Turn-by-turn navigation inside Rush (no external Google Maps).
///
/// Pops `true` when the driver taps "I've arrived".
class InAppNavigationPage extends StatefulWidget {
  const InAppNavigationPage({
    super.key,
    required this.destination,
    required this.title,
    required this.subtitle,
    this.isCar = true,
    this.isPickup = true,
    this.destinationIsStore = false,
  });

  final LatLng destination;
  final String title;
  final String subtitle;
  final bool isCar;
  final bool isPickup;

  /// Shop pickups show a store pin; people show a person pin.
  final bool destinationIsStore;

  @override
  State<InAppNavigationPage> createState() => _InAppNavigationPageState();
}

class _InAppNavigationPageState extends State<InAppNavigationPage> {
  static const _distance = Distance();

  /// Off the line by more than this → ask Google for a new route.
  static const _offRouteMeters = 60.0;

  final Completer<gmaps.GoogleMapController> _map = Completer();
  StreamSubscription<Position>? _gps;

  LatLng? _me;
  double _heading = 0;
  DrivingRoute? _route;
  int _step = 0;
  bool _routing = false;
  bool _noRoute = false;
  bool _follow = true;
  DateTime _lastReroute = DateTime.fromMillisecondsSinceEpoch(0);

  MapMarkerKind get _vehicleKind =>
      widget.isCar ? MapMarkerKind.car : MapMarkerKind.motorcycle;

  @override
  void initState() {
    super.initState();
    Future.wait([
      MapMarkerIcons.load(_vehicleKind),
      MapMarkerIcons.load(
        widget.destinationIsStore ? MapMarkerKind.store : MapMarkerKind.person,
      ),
    ]).then((_) {
      if (mounted) setState(() {});
    });
    _startGps();
  }

  @override
  void dispose() {
    _gps?.cancel();
    super.dispose();
  }

  Future<void> _startGps() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      if (mounted) setState(() => _noRoute = true);
      return;
    }
    _gps = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 3,
      ),
    ).listen(_onPosition);
  }

  void _onPosition(Position p) {
    final me = LatLng(p.latitude, p.longitude);
    final prev = _me;
    var heading = _heading;
    if (p.heading > 0 && p.speed > 1) {
      heading = p.heading;
    } else if (prev != null && _distance(prev, me) > 4) {
      heading = _distance.bearing(prev, me);
    }
    setState(() {
      _me = me;
      _heading = heading;
    });
    _advanceStep(me);
    final route = _route;
    if (route == null) {
      if (!_routing) _reroute(me);
    } else if (_distanceToRoute(me, route) > _offRouteMeters &&
        DateTime.now().difference(_lastReroute).inSeconds > 10) {
      _reroute(me);
    }
    if (_follow) _moveCamera();
  }

  Future<void> _reroute(LatLng from) async {
    _routing = true;
    _lastReroute = DateTime.now();
    final route = await RoutesService.instance.route(
      from,
      widget.destination,
      twoWheeler: !widget.isCar,
      languageCode: trLanguage,
    );
    _routing = false;
    if (!mounted) return;
    setState(() {
      _route = route;
      _step = 0;
      _noRoute = route == null;
    });
    if (_me != null) _advanceStep(_me!);
  }

  /// Move to the next instruction once the driver reaches its start point.
  void _advanceStep(LatLng me) {
    final steps = _route?.steps ?? const <RouteStep>[];
    var i = _step;
    while (i + 1 < steps.length && _distance(me, steps[i + 1].start) < 25) {
      i++;
    }
    if (i != _step) setState(() => _step = i);
  }

  double _distanceToRoute(LatLng me, DrivingRoute route) {
    var best = double.infinity;
    for (final p in route.points) {
      final d = _distance(me, p);
      if (d < best) best = d;
    }
    return best;
  }

  /// Meters left along the route line from the closest point to the end.
  double _remainingMeters() {
    final me = _me;
    final route = _route;
    if (me == null) return 0;
    if (route == null || route.points.isEmpty) {
      return _distance(me, widget.destination);
    }
    var nearest = 0;
    var best = double.infinity;
    for (var i = 0; i < route.points.length; i++) {
      final d = _distance(me, route.points[i]);
      if (d < best) {
        best = d;
        nearest = i;
      }
    }
    var sum = best;
    for (var i = nearest; i < route.points.length - 1; i++) {
      sum += _distance(route.points[i], route.points[i + 1]);
    }
    return sum;
  }

  Future<void> _moveCamera() async {
    final me = _me;
    if (me == null || !_map.isCompleted) return;
    final c = await _map.future;
    await c.animateCamera(
      gmaps.CameraUpdate.newCameraPosition(
        gmaps.CameraPosition(
          target: gmaps.LatLng(me.latitude, me.longitude),
          zoom: 17.5,
          bearing: _heading,
          tilt: 50,
        ),
      ),
    );
  }

  Future<void> _overview() async {
    final me = _me;
    if (me == null || !_map.isCompleted) return;
    setState(() => _follow = false);
    final pts = [me, widget.destination, ...?_route?.points];
    var s = pts.first.latitude, n = s, w = pts.first.longitude, e = w;
    for (final p in pts) {
      s = math.min(s, p.latitude);
      n = math.max(n, p.latitude);
      w = math.min(w, p.longitude);
      e = math.max(e, p.longitude);
    }
    final c = await _map.future;
    await c.animateCamera(
      gmaps.CameraUpdate.newLatLngBounds(
        gmaps.LatLngBounds(
          southwest: gmaps.LatLng(s, w),
          northeast: gmaps.LatLng(n, e),
        ),
        60,
      ),
    );
  }

  static String _km(double meters) => meters >= 1000
      ? '${(meters / 1000).toStringAsFixed(1)} ${tr('km')}'
      : '${(meters / 10).round() * 10} ${tr('m')}';

  static IconData _maneuverIcon(String m) {
    if (m.contains('UTURN')) return Icons.u_turn_left_rounded;
    if (m.contains('ROUNDABOUT')) return Icons.roundabout_right_rounded;
    if (m.contains('RAMP') || m.contains('FORK') || m.contains('MERGE')) {
      return m.contains('LEFT')
          ? Icons.fork_left_rounded
          : Icons.fork_right_rounded;
    }
    if (m.contains('SLIGHT_LEFT')) return Icons.turn_slight_left_rounded;
    if (m.contains('SLIGHT_RIGHT')) return Icons.turn_slight_right_rounded;
    if (m.contains('SHARP_LEFT')) return Icons.turn_sharp_left_rounded;
    if (m.contains('SHARP_RIGHT')) return Icons.turn_sharp_right_rounded;
    if (m.contains('LEFT')) return Icons.turn_left_rounded;
    if (m.contains('RIGHT')) return Icons.turn_right_rounded;
    return Icons.straight_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final me = _me;
    final route = _route;
    final steps = route?.steps ?? const <RouteStep>[];
    final next = _step + 1 < steps.length ? steps[_step + 1] : null;
    final current = steps.isEmpty ? null : steps[_step];
    final banner = next ?? current;
    final toBanner =
        me != null && banner != null ? _distance(me, banner.start) : null;
    final remaining = _remainingMeters();
    final etaMin = route == null || route.distanceMeters <= 0
        ? null
        : (route.durationSeconds * (remaining / route.distanceMeters) / 60)
            .ceil();
    final vehicleIcon = MapMarkerIcons.cached(_vehicleKind);
    final destKind =
        widget.destinationIsStore ? MapMarkerKind.store : MapMarkerKind.person;

    return Scaffold(
      body: Stack(
        children: [
          Listener(
            // A finger dragging the map stops auto-follow until "Re-centre".
            onPointerMove: (_) {
              if (_follow) setState(() => _follow = false);
            },
            child: gmaps.GoogleMap(
              initialCameraPosition: gmaps.CameraPosition(
                target: gmaps.LatLng(
                  widget.destination.latitude,
                  widget.destination.longitude,
                ),
                zoom: 15,
              ),
              onMapCreated: (c) {
                if (!_map.isCompleted) _map.complete(c);
                if (_follow) _moveCamera();
              },
              markers: {
                gmaps.Marker(
                  markerId: const gmaps.MarkerId('dest'),
                  position: gmaps.LatLng(
                    widget.destination.latitude,
                    widget.destination.longitude,
                  ),
                  icon: MapMarkerIcons.cached(destKind) ??
                      gmaps.BitmapDescriptor.defaultMarker,
                  anchor: const Offset(0.5, 1),
                ),
                if (me != null)
                  gmaps.Marker(
                    markerId: const gmaps.MarkerId('me'),
                    position: gmaps.LatLng(me.latitude, me.longitude),
                    icon: vehicleIcon ??
                        gmaps.BitmapDescriptor.defaultMarkerWithHue(
                          gmaps.BitmapDescriptor.hueAzure,
                        ),
                    anchor: const Offset(0.5, 0.5),
                    flat: true,
                    zIndexInt: 2,
                  ),
              },
              polylines: {
                if (route != null)
                  gmaps.Polyline(
                    polylineId: const gmaps.PolylineId('route'),
                    points: [
                      for (final p in route.points)
                        gmaps.LatLng(p.latitude, p.longitude),
                    ],
                    color: AppColors.primary,
                    width: 7,
                  )
                else if (me != null && _noRoute)
                  gmaps.Polyline(
                    polylineId: const gmaps.PolylineId('direct'),
                    points: [
                      gmaps.LatLng(me.latitude, me.longitude),
                      gmaps.LatLng(
                        widget.destination.latitude,
                        widget.destination.longitude,
                      ),
                    ],
                    color: AppColors.grey400,
                    width: 4,
                    patterns: [
                      gmaps.PatternItem.dash(16),
                      gmaps.PatternItem.gap(10),
                    ],
                  ),
              },
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              trafficEnabled: true,
              buildingsEnabled: true,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                    color: AppColors.white,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Material(
                      color: AppColors.primaryDeep,
                      elevation: 4,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              banner == null
                                  ? Icons.navigation_rounded
                                  : _maneuverIcon(banner.maneuver),
                              color: Colors.white,
                              size: 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (toBanner != null)
                                    Text(
                                      _km(toBanner),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  Text(
                                    banner?.instruction.isNotEmpty ?? false
                                        ? banner!.instruction
                                        : (me == null
                                            ? tr('Finding your location…')
                                            : _noRoute
                                                ? tr(
                                                    tr('Route unavailable. Head to the pin.'),
                                                  )
                                                : tr('Calculating route…')),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 200,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'overview',
                  backgroundColor: AppColors.white,
                  onPressed: _overview,
                  child: const Icon(
                    Icons.zoom_out_map_rounded,
                    color: AppColors.grey800,
                  ),
                ),
                const SizedBox(height: 10),
                if (!_follow)
                  FloatingActionButton.small(
                    heroTag: 'recenter',
                    backgroundColor: AppColors.primary,
                    onPressed: () {
                      setState(() => _follow = true);
                      _moveCamera();
                    },
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              color: AppColors.white,
              elevation: 12,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            etaMin == null ? '—' : '$etaMin ${tr('min')}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            me == null ? '' : _km(remaining),
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.grey600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '${widget.title} · ${widget.subtitle}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.grey700),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(
                            widget.isPickup
                                ? tr('Arrived at pickup')
                                : tr('Arrived at drop-off'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

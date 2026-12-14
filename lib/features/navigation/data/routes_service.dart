import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

/// One turn instruction of a route ("Turn right onto Sheikh Zayed Rd").
class RouteStep {
  const RouteStep({
    required this.instruction,
    required this.maneuver,
    required this.distanceMeters,
    required this.start,
  });

  final String instruction;

  /// Google maneuver code, e.g. TURN_RIGHT, ROUNDABOUT_LEFT, STRAIGHT.
  final String maneuver;
  final double distanceMeters;
  final LatLng start;
}

/// A street route from the driver to a stop.
class DrivingRoute {
  const DrivingRoute({
    required this.points,
    required this.steps,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<LatLng> points;
  final List<RouteStep> steps;
  final double distanceMeters;
  final int durationSeconds;
}

/// Street routes from Google Routes API, used by in-app navigation.
class RoutesService {
  RoutesService._();
  static final RoutesService instance = RoutesService._();

  static const _channel = MethodChannel('rush/maps_config');
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  Map<String, String>? _headers;
  bool _loaded = false;

  Future<bool> _ensureConfig() async {
    if (_loaded) return _headers != null;
    _loaded = true;
    try {
      final cfg = await _channel.invokeMapMethod<String, dynamic>('get');
      final key = (cfg?['apiKey'] as String?)?.trim() ?? '';
      if (key.isEmpty || key.startsWith(r'${')) return false;
      final pkg = cfg?['package'];
      final cert = cfg?['cert'];
      _headers = {
        'X-Goog-Api-Key': key,
        if (pkg is String) 'X-Android-Package': pkg,
        if (cert is String) 'X-Android-Cert': cert,
      };
      return true;
    } on Object catch (e) {
      debugPrint('RoutesService config unavailable: $e');
      return false;
    }
  }

  /// Route from [from] to [to]; null when the API is unavailable.
  Future<DrivingRoute?> route(
    LatLng from,
    LatLng to, {
    bool twoWheeler = false,
    String languageCode = 'en',
  }) async {
    if (await _ensureConfig()) {
      if (twoWheeler) {
        final r = await _request(from, to, 'TWO_WHEELER', languageCode);
        if (r != null) return r;
      }
      final r = await _request(from, to, 'DRIVE', languageCode);
      if (r != null) return r;
    }
    // Google unavailable (key restricted / API off): free OSRM road routing.
    return _osrm(from, to);
  }

  Future<DrivingRoute?> _osrm(LatLng from, LatLng to) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'https://router.project-osrm.org/route/v1/driving/'
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
        queryParameters: {
          'overview': 'full',
          'geometries': 'polyline',
          'steps': 'true',
        },
      );
      final routes = (res.data?['routes'] as List?) ?? const [];
      if (routes.isEmpty) return null;
      final r = routes.first as Map;
      final steps = <RouteStep>[];
      for (final leg in (r['legs'] as List?) ?? const []) {
        for (final s in ((leg as Map)['steps'] as List?) ?? const []) {
          final step = s as Map;
          final m = (step['maneuver'] as Map?) ?? const {};
          final loc = (m['location'] as List?) ?? const [];
          if (loc.length < 2) continue;
          final type = (m['type'] as String?) ?? '';
          final mod = (m['modifier'] as String?) ?? '';
          final name = (step['name'] as String?) ?? '';
          steps.add(
            RouteStep(
              instruction: name,
              maneuver: _osrmManeuver(type, mod),
              distanceMeters: ((step['distance'] as num?) ?? 0).toDouble(),
              start: LatLng(
                (loc[1] as num).toDouble(),
                (loc[0] as num).toDouble(),
              ),
            ),
          );
        }
      }
      return DrivingRoute(
        points: decodePolyline((r['geometry'] as String?) ?? ''),
        steps: steps,
        distanceMeters: ((r['distance'] as num?) ?? 0).toDouble(),
        durationSeconds: ((r['duration'] as num?) ?? 0).round(),
      );
    } on DioException catch (e) {
      debugPrint('OSRM route failed: ${e.message}');
      return null;
    }
  }

  static String _osrmManeuver(String type, String mod) {
    if (type == 'roundabout' || type == 'rotary') {
      return mod.contains('left') ? 'ROUNDABOUT_LEFT' : 'ROUNDABOUT_RIGHT';
    }
    if (mod == 'uturn') return 'UTURN_LEFT';
    const map = {
      'right': 'TURN_RIGHT',
      'left': 'TURN_LEFT',
      'slight right': 'TURN_SLIGHT_RIGHT',
      'slight left': 'TURN_SLIGHT_LEFT',
      'sharp right': 'TURN_SHARP_RIGHT',
      'sharp left': 'TURN_SHARP_LEFT',
    };
    return map[mod] ?? 'STRAIGHT';
  }

  Future<DrivingRoute?> _request(
    LatLng from,
    LatLng to,
    String mode,
    String languageCode,
  ) async {
    Map<String, dynamic> wp(LatLng p) => {
          'location': {
            'latLng': {'latitude': p.latitude, 'longitude': p.longitude},
          },
        };
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'https://routes.googleapis.com/directions/v2:computeRoutes',
        data: {
          'origin': wp(from),
          'destination': wp(to),
          'travelMode': mode,
          if (mode == 'DRIVE') 'routingPreference': 'TRAFFIC_AWARE',
          'languageCode': languageCode,
          'units': 'METRIC',
        },
        options: Options(
          headers: {
            ..._headers!,
            'X-Goog-FieldMask': 'routes.distanceMeters,routes.duration,'
                'routes.polyline.encodedPolyline,'
                'routes.legs.steps.distanceMeters,'
                'routes.legs.steps.startLocation,'
                'routes.legs.steps.navigationInstruction',
          },
        ),
      );
      final routes = (res.data?['routes'] as List?) ?? const [];
      if (routes.isEmpty) return null;
      final r = routes.first as Map;
      final encoded = (r['polyline'] as Map?)?['encodedPolyline'] as String?;
      if (encoded == null) return null;
      final steps = <RouteStep>[];
      for (final leg in (r['legs'] as List?) ?? const []) {
        for (final s in ((leg as Map)['steps'] as List?) ?? const []) {
          final step = s as Map;
          final nav = step['navigationInstruction'] as Map?;
          final ll = (step['startLocation'] as Map?)?['latLng'] as Map?;
          if (ll == null) continue;
          steps.add(
            RouteStep(
              instruction: (nav?['instructions'] as String?) ?? '',
              maneuver: (nav?['maneuver'] as String?) ?? '',
              distanceMeters:
                  ((step['distanceMeters'] as num?) ?? 0).toDouble(),
              start: LatLng(
                (ll['latitude'] as num).toDouble(),
                (ll['longitude'] as num).toDouble(),
              ),
            ),
          );
        }
      }
      final duration = (r['duration'] as String?) ?? '0s';
      return DrivingRoute(
        points: decodePolyline(encoded),
        steps: steps,
        distanceMeters: ((r['distanceMeters'] as num?) ?? 0).toDouble(),
        durationSeconds: int.tryParse(duration.replaceAll('s', '')) ?? 0,
      );
    } on DioException catch (e) {
      debugPrint('Routes failed ($mode): ${e.response?.data ?? e.message}');
      return null;
    }
  }
}

/// Google encoded polyline → points.
List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;
  while (index < encoded.length) {
    for (var i = 0; i < 2; i++) {
      var shift = 0;
      var result = 0;
      int b;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final delta = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      if (i == 0) {
        lat += delta;
      } else {
        lng += delta;
      }
    }
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}

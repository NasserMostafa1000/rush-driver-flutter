import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/tr.dart';
import '../data/datasources/routes_service.dart';

/// Pure helpers for the in-app navigation screen.
abstract final class NavigationFormat {
  static const _distance = Distance();

  /// Shortest straight-line distance (meters) from [me] to any route point.
  static double distanceToRoute(LatLng me, DrivingRoute route) {
    var best = double.infinity;
    for (final p in route.points) {
      final d = _distance(me, p);
      if (d < best) best = d;
    }
    return best;
  }

  static String km(double meters) => meters >= 1000
      ? '${(meters / 1000).toStringAsFixed(1)} ${tr('km')}'
      : '${(meters / 10).round() * 10} ${tr('m')}';

  static IconData maneuverIcon(String m) {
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

  /// Meters left along [route] from the point closest to [me] to the end;
  /// straight-line to [destination] when there is no route yet.
  static double remainingMeters(
    LatLng me,
    DrivingRoute? route,
    LatLng destination,
  ) {
    if (route == null || route.points.isEmpty) {
      return _distance(me, destination);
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
}

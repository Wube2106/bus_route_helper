import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../../routes/domain/models.dart';

class RouteMapGeometry {
  const RouteMapGeometry(this.points, {this.incomplete = false});

  final List<LatLng> points;
  final bool incomplete;
}

List<LatLng> routeMapCameraPoints(
  List<Stop> stops,
  List<LatLng> geometry,
  LatLng? location,
) => [
  for (final stop in stops) LatLng(stop.latitude, stop.longitude),
  ...geometry,
  ?location,
];

// A stop farther than 100 m from the supplied line cannot be safely snapped.
const _maxSnapMeters = 100.0;
const _earthRadius = 6371008.8;

class _Projection {
  const _Projection(this.index, this.fraction, this.point, this.distance);
  final int index;
  final double fraction;
  final LatLng point;
  final double distance;
  double get position => index + fraction;
}

_Projection _project(LatLng stop, List<LatLng> points) {
  final scale = math.cos(stop.latitude * math.pi / 180);
  double x(double longitude) =>
      (longitude - stop.longitude) * math.pi / 180 * _earthRadius * scale;
  double y(double latitude) =>
      (latitude - stop.latitude) * math.pi / 180 * _earthRadius;
  _Projection? best;
  for (var i = 0; i < points.length - 1; i++) {
    final a = points[i], b = points[i + 1];
    final ax = x(a.longitude), ay = y(a.latitude);
    final dx = x(b.longitude) - ax, dy = y(b.latitude) - ay;
    final length = dx * dx + dy * dy;
    final t = length == 0
        ? 0.0
        : (-(ax * dx + ay * dy) / length).clamp(0.0, 1.0);
    final distance = math.sqrt(
      math.pow(ax + t * dx, 2) + math.pow(ay + t * dy, 2),
    );
    if (best == null || distance < best.distance) {
      best = _Projection(
        i,
        t,
        LatLng(
          a.latitude + t * (b.latitude - a.latitude),
          a.longitude + t * (b.longitude - a.longitude),
        ),
        distance,
      );
    }
  }
  return best!;
}

/// Uses only supplied shape segments. A selected journey is clipped to them
/// when both endpoints can be located in travel order.
RouteMapGeometry routeMapGeometry({
  required List<Stop> stops,
  required List<RouteShapePoint> shapePoints,
  String? boardStopId,
  String? alightStopId,
}) {
  if (stops.isEmpty ||
      shapePoints.length < 2 ||
      shapePoints.any(
        (p) =>
            !p.latitude.isFinite ||
            !p.longitude.isFinite ||
            p.latitude.abs() > 90 ||
            p.longitude.abs() > 180,
      )) {
    return const RouteMapGeometry([], incomplete: true);
  }
  final points = [for (final p in shapePoints) LatLng(p.latitude, p.longitude)];
  final first = _project(
    LatLng(stops.first.latitude, stops.first.longitude),
    points,
  );
  final last = _project(
    LatLng(stops.last.latitude, stops.last.longitude),
    points,
  );
  final incomplete =
      first.distance > _maxSnapMeters ||
      last.distance > _maxSnapMeters ||
      first.position >= last.position;
  final board = stops.indexWhere((s) => s.id == boardStopId);
  final alight = stops.indexWhere((s) => s.id == alightStopId);
  if (board < 0 ||
      alight <= board ||
      (board == 0 && alight == stops.length - 1)) {
    return RouteMapGeometry(points, incomplete: incomplete);
  }
  final start = _project(
    LatLng(stops[board].latitude, stops[board].longitude),
    points,
  );
  final end = _project(
    LatLng(stops[alight].latitude, stops[alight].longitude),
    points,
  );
  if (start.distance > _maxSnapMeters ||
      end.distance > _maxSnapMeters ||
      start.position >= end.position) {
    return const RouteMapGeometry([], incomplete: true);
  }
  return RouteMapGeometry([
    start.point,
    for (var i = start.index + 1; i <= end.index; i++) points[i],
    end.point,
  ]);
}

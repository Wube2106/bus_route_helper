import '../domain/models.dart';
import '../domain/route_repository.dart';
import 'journey_stop_range.dart';
import 'sample_data.dart';

class InMemoryRouteRepository implements RouteRepository {
  List<RouteStop> _orderedRouteStops(String routeId) =>
      sampleRouteStops.where((rs) => rs.routeId == routeId).toList()
        ..sort((a, b) => a.position.compareTo(b.position));

  @override
  Future<List<Stop>> popularStops() async =>
      sampleStops.where((s) => s.isPopular).toList();

  @override
  Future<List<Stop>> searchStops(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return sampleStops;
    return sampleStops.where((s) => s.name.toLowerCase().contains(q)).toList();
  }

  @override
  Future<Stop?> stopById(String id) async =>
      sampleStops.where((s) => s.id == id).firstOrNull;

  @override
  Future<BusRoute?> routeById(String id) async =>
      sampleRoutes.where((r) => r.id == id).firstOrNull;

  @override
  Future<List<BusRoute>> findRoutes({
    required String boardStopId,
    required String alightStopId,
  }) async {
    if (boardStopId == alightStopId) return [];

    return sampleRoutes.where((route) {
      final ids = _orderedRouteStops(route.id).map((rs) => rs.stopId).toList();
      return journeyStopRange(
            ids,
            boardStopId: boardStopId,
            alightStopId: alightStopId,
          ) !=
          null;
    }).toList();
  }

  @override
  Future<List<Stop>> stopsOfRoute(String routeId) async {
    final ordered = _orderedRouteStops(routeId);
    return [
      for (final rs in ordered)
        sampleStops.firstWhere((s) => s.id == rs.stopId),
    ];
  }

  @override
  Future<List<Stop>> stopsForJourney({
    required String routeId,
    required String boardStopId,
    required String alightStopId,
  }) async {
    if (boardStopId == alightStopId) return [];

    final stops = await stopsOfRoute(routeId);
    final range = journeyStopRange(
      stops.map((stop) => stop.id).toList(),
      boardStopId: boardStopId,
      alightStopId: alightStopId,
    );
    return range == null ? [] : stops.sublist(range.start, range.end + 1);
  }

  @override
  Future<List<RouteShapePoint>> shapePointsOfRoute(String routeId) async => [];
  @override
  Future<Fare?> fareFor({
    required String routeId,
    required String fromStopId,
    required String toStopId,
  }) async => sampleFares
      .where(
        (f) =>
            f.routeId == routeId &&
            f.fromStopId == fromStopId &&
            f.toStopId == toStopId,
      )
      .firstOrNull;
}

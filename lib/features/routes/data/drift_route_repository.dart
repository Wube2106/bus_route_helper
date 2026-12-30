import 'package:drift/drift.dart';

import '../domain/models.dart' as domain;
import '../domain/route_repository.dart';
import 'database/app_database.dart';
import 'journey_stop_range.dart';

class DriftRouteRepository implements RouteRepository {
  DriftRouteRepository(this._db);

  final AppDatabase _db;

  domain.Stop _mapStop(Stop row) => domain.Stop(
    id: row.id,
    name: row.name,
    latitude: row.latitude,
    longitude: row.longitude,
    isPopular: row.isPopular,
  );

  domain.BusRoute _mapRoute(BusRoute row) => domain.BusRoute(
    id: row.id,
    name: row.name,
    type: domain.TransportType.values.byName(row.type),
  );

  domain.Fare _mapFare(Fare row) => domain.Fare(
    routeId: row.routeId,
    fromStopId: row.fromStopId,
    toStopId: row.toStopId,
    amountEtb: row.amountEtb,
    checkedOn: row.checkedOn,
  );

  @override
  Future<List<domain.Stop>> popularStops() async {
    final rows = await (_db.select(
      _db.stops,
    )..where((stop) => stop.isPopular.equals(true))).get();
    return rows.map(_mapStop).toList();
  }

  @override
  Future<List<domain.Stop>> searchStops(String query) async {
    final normalizedQuery = query.trim().toLowerCase();
    final rows = await _db.select(_db.stops).get();
    return [
      for (final row in rows)
        if (row.name.toLowerCase().contains(normalizedQuery)) _mapStop(row),
    ];
  }

  @override
  Future<domain.Stop?> stopById(String id) async {
    final row = await (_db.select(
      _db.stops,
    )..where((stop) => stop.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapStop(row);
  }

  @override
  Future<domain.BusRoute?> routeById(String id) async {
    final row = await (_db.select(
      _db.busRoutes,
    )..where((route) => route.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRoute(row);
  }

  @override
  Future<List<domain.BusRoute>> findRoutes({
    required String boardStopId,
    required String alightStopId,
  }) async {
    if (boardStopId == alightStopId) return [];
    final routeStops = await (_db.select(
      _db.routeStops,
    )..orderBy([(item) => OrderingTerm.asc(item.position)])).get();
    final stopIdsByRoute = <String, List<String>>{};
    for (final stop in routeStops) {
      (stopIdsByRoute[stop.routeId] ??= []).add(stop.stopId);
    }
    final matchingRouteIds = [
      for (final entry in stopIdsByRoute.entries)
        if (journeyStopRange(
              entry.value,
              boardStopId: boardStopId,
              alightStopId: alightStopId,
            ) !=
            null)
          entry.key,
    ];

    if (matchingRouteIds.isEmpty) return [];

    final rows = await (_db.select(
      _db.busRoutes,
    )..where((route) => route.id.isIn(matchingRouteIds))).get();

    final orderedRows = rows.toList()
      ..sort((a, b) {
        final typeComparison = a.type.compareTo(b.type);
        if (typeComparison != 0) return typeComparison;
        return a.id.compareTo(b.id);
      });
    return orderedRows.map(_mapRoute).toList();
  }

  @override
  Future<List<domain.Stop>> stopsOfRoute(String routeId) async {
    final routeStopRows =
        await (_db.select(_db.routeStops)
              ..where((item) => item.routeId.equals(routeId))
              ..orderBy([(item) => OrderingTerm.asc(item.position)]))
            .get();

    if (routeStopRows.isEmpty) return [];

    final stopIds = routeStopRows.map((item) => item.stopId).toList();

    final stopRows = await (_db.select(
      _db.stops,
    )..where((stop) => stop.id.isIn(stopIds))).get();

    final stopsById = {for (final stop in stopRows) stop.id: stop};

    return [
      for (final routeStop in routeStopRows)
        if (stopsById[routeStop.stopId] != null)
          _mapStop(stopsById[routeStop.stopId]!),
    ];
  }

  @override
  Future<List<domain.Stop>> stopsForJourney({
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
  Future<List<domain.RouteShapePoint>> shapePointsOfRoute(
    String routeId,
  ) async {
    final rows =
        await (_db.select(_db.routeShapePoints)
              ..where((point) => point.routeId.equals(routeId))
              ..orderBy([(point) => OrderingTerm.asc(point.position)]))
            .get();

    return rows
        .map(
          (point) => domain.RouteShapePoint(
            routeId: point.routeId,
            position: point.position,
            latitude: point.latitude,
            longitude: point.longitude,
          ),
        )
        .toList();
  }

  @override
  Future<domain.Fare?> fareFor({
    required String routeId,
    required String fromStopId,
    required String toStopId,
  }) async {
    final row =
        await (_db.select(_db.fares)..where(
              (fare) =>
                  fare.routeId.equals(routeId) &
                  fare.fromStopId.equals(fromStopId) &
                  fare.toStopId.equals(toStopId),
            ))
            .getSingleOrNull();

    return row == null ? null : _mapFare(row);
  }
}

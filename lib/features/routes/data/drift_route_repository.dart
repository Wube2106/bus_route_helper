import 'package:drift/drift.dart';

import '../domain/models.dart' as domain;
import '../domain/route_repository.dart';
import 'database/app_database.dart';
import 'sample_data.dart';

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
    final normalizedQuery = query.trim();
    final queryBuilder = _db.select(_db.stops);

    if (normalizedQuery.isNotEmpty) {
      queryBuilder.where((stop) => stop.name.like('%$normalizedQuery%'));
    }

    final rows = await queryBuilder.get();
    return rows.map(_mapStop).toList();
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
    final routeStops = await _db.select(_db.routeStops).get();

    final boardPositions = {
      for (final item in routeStops.where((item) => item.stopId == boardStopId))
        item.routeId: item.position,
    };

    final alightPositions = {
      for (final item in routeStops.where(
        (item) => item.stopId == alightStopId,
      ))
        item.routeId: item.position,
    };

    final matchingRouteIds = boardPositions.entries
        .where((entry) {
          final alightPosition = alightPositions[entry.key];
          return alightPosition != null && entry.value != alightPosition;
        })
        .map((entry) => entry.key)
        .toList();

    if (matchingRouteIds.isEmpty) return [];

    final rows = await (_db.select(
      _db.busRoutes,
    )..where((route) => route.id.isIn(matchingRouteIds))).get();

    final routeOrder = {
      for (var index = 0; index < sampleRoutes.length; index++)
        sampleRoutes[index].id: index,
    };

    final orderedRows = rows.toList()
      ..sort((a, b) {
        final aOrder = routeOrder[a.id] ?? sampleRoutes.length;
        final bOrder = routeOrder[b.id] ?? sampleRoutes.length;
        final orderComparison = aOrder.compareTo(bOrder);

        if (orderComparison != 0) return orderComparison;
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
    final boardIndex = stops.indexWhere((stop) => stop.id == boardStopId);
    final alightIndex = stops.indexWhere((stop) => stop.id == alightStopId);

    if (boardIndex < 0 || alightIndex < 0) return [];

    final start = boardIndex < alightIndex ? boardIndex : alightIndex;
    final end = boardIndex < alightIndex ? alightIndex : boardIndex;
    final segment = stops.sublist(start, end + 1);

    return boardIndex < alightIndex ? segment : segment.reversed.toList();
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

import 'package:drift/drift.dart';

import 'database/app_database.dart';
import 'gtfs_dataset.dart';
import '../domain/models.dart' as domain;

Future<void> importGtfsDataset(
  AppDatabase db,
  GtfsDataset dataset, {
  List<domain.Fare> fares = const [],
}) {
  return db.transaction(
    () => importGtfsDatasetInTransaction(db, dataset, fares: fares),
  );
}

/// Imports the complete GTFS dataset inside the caller's transaction.
///
/// The caller is responsible for opening the transaction.
Future<void> importGtfsDatasetInTransaction(
  AppDatabase db,
  GtfsDataset dataset, {
  List<domain.Fare> fares = const [],
}) async {
  for (final corridor in dataset.routes) {
    for (final type in ['anbessa', 'minibus']) {
      final routeId = '${type}_${corridor.id}';

      final existingRoute = await (db.select(
        db.busRoutes,
      )..where((route) => route.id.equals(routeId))).getSingleOrNull();

      if (existingRoute != null) {
        throw StateError(
          'GTFS route $routeId already exists. '
          'Refusing to import duplicate data.',
        );
      }

      await db
          .into(db.busRoutes)
          .insert(
            BusRoutesCompanion.insert(
              id: routeId,
              name: '${corridor.journey} (${corridor.name})',
              type: type,
            ),
          );

      for (final stop in corridor.stops) {
        final existingStop = await (db.select(
          db.stops,
        )..where((row) => row.id.equals(stop.id))).getSingleOrNull();

        if (existingStop == null) {
          await db
              .into(db.stops)
              .insert(
                StopsCompanion.insert(
                  id: stop.id,
                  name: stop.name,
                  latitude: stop.latitude,
                  longitude: stop.longitude,
                  isPopular: const Value(false),
                ),
              );
        } else if (existingStop.name != stop.name ||
            existingStop.latitude != stop.latitude ||
            existingStop.longitude != stop.longitude) {
          throw StateError(
            'GTFS stop ${stop.id} conflicts with an existing stop.',
          );
        }

        await db
            .into(db.routeStops)
            .insert(
              RouteStopsCompanion.insert(
                routeId: routeId,
                stopId: stop.id,
                position: stop.sequence,
              ),
            );
      }

      for (var index = 0; index < corridor.shapePoints.length; index++) {
        final point = corridor.shapePoints[index];

        await db
            .into(db.routeShapePoints)
            .insert(
              RouteShapePointsCompanion.insert(
                routeId: routeId,
                position: index,
                latitude: point.latitude,
                longitude: point.longitude,
              ),
            );
      }
    }
  }
  await insertConfirmedRouteFares(db, fares);
}

/// Inserts verified fares missing from an otherwise validated GTFS database.
Future<void> insertConfirmedRouteFares(
  AppDatabase db,
  List<domain.Fare> fares, {
  Set<String> existingRouteIds = const {},
}) async {
  for (final fare in fares) {
    if (existingRouteIds.contains(fare.routeId)) continue;
    await db
        .into(db.fares)
        .insert(
          FaresCompanion.insert(
            routeId: fare.routeId,
            fromStopId: fare.fromStopId,
            toStopId: fare.toStopId,
            amountEtb: fare.amountEtb,
            checkedOn: fare.checkedOn,
          ),
        );
  }
}

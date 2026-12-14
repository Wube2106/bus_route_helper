import 'package:drift/drift.dart';

import '../sample_data.dart';
import 'app_database.dart';

Future<void> seedDatabase(AppDatabase db) async {
  await db.transaction(() async {
    final existingStops = await db.select(db.stops).get();
    final existingRoutes = await db.select(db.busRoutes).get();
    final existingRouteStops = await db.select(db.routeStops).get();
    final existingFares = await db.select(db.fares).get();

    final isEmpty =
        existingStops.isEmpty &&
        existingRoutes.isEmpty &&
        existingRouteStops.isEmpty &&
        existingFares.isEmpty;

    if (!isEmpty) {
      final stopsMatch =
          existingStops.length == sampleStops.length &&
          sampleStops.every((expected) {
            final matches = existingStops.where((row) => row.id == expected.id);

            if (matches.length != 1) return false;

            final actual = matches.single;
            return actual.name == expected.name &&
                actual.latitude == expected.latitude &&
                actual.longitude == expected.longitude &&
                actual.isPopular == expected.isPopular;
          });

      final routesMatch =
          existingRoutes.length == sampleRoutes.length &&
          sampleRoutes.every((expected) {
            final matches = existingRoutes.where(
              (row) => row.id == expected.id,
            );

            if (matches.length != 1) return false;

            final actual = matches.single;
            return actual.name == expected.name &&
                actual.type == expected.type.name;
          });

      final routeStopsMatch =
          existingRouteStops.length == sampleRouteStops.length &&
          sampleRouteStops.every((expected) {
            final matches = existingRouteStops.where(
              (row) =>
                  row.routeId == expected.routeId &&
                  row.stopId == expected.stopId,
            );

            if (matches.length != 1) return false;

            return matches.single.position == expected.position;
          });

      final faresMatch =
          existingFares.length == sampleFares.length &&
          sampleFares.every((expected) {
            final matches = existingFares.where(
              (row) =>
                  row.routeId == expected.routeId &&
                  row.fromStopId == expected.fromStopId &&
                  row.toStopId == expected.toStopId,
            );

            if (matches.length != 1) return false;

            final actual = matches.single;
            return actual.amountEtb == expected.amountEtb &&
                actual.checkedOn == expected.checkedOn;
          });

      if (stopsMatch && routesMatch && routeStopsMatch && faresMatch) {
        return;
      }

      throw StateError(
        'The transport database is partially populated or its data '
        'does not match the expected M1 dataset. '
        'The existing data was not modified.',
      );
    }

    await db.batch((batch) {
      batch.insertAll(
        db.stops,
        sampleStops
            .map(
              (stop) => StopsCompanion.insert(
                id: stop.id,
                name: stop.name,
                latitude: stop.latitude,
                longitude: stop.longitude,
                isPopular: Value(stop.isPopular),
              ),
            )
            .toList(),
      );

      batch.insertAll(
        db.busRoutes,
        sampleRoutes
            .map(
              (route) => BusRoutesCompanion.insert(
                id: route.id,
                name: route.name,
                type: route.type.name,
              ),
            )
            .toList(),
      );

      batch.insertAll(
        db.routeStops,
        sampleRouteStops
            .map(
              (routeStop) => RouteStopsCompanion.insert(
                routeId: routeStop.routeId,
                stopId: routeStop.stopId,
                position: routeStop.position,
              ),
            )
            .toList(),
      );

      batch.insertAll(
        db.fares,
        sampleFares
            .map(
              (fare) => FaresCompanion.insert(
                routeId: fare.routeId,
                fromStopId: fare.fromStopId,
                toStopId: fare.toStopId,
                amountEtb: fare.amountEtb,
                checkedOn: fare.checkedOn,
              ),
            )
            .toList(),
      );
    });
  });
}

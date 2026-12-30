import '../sample_data.dart';
import '../gtfs_dataset.dart';
import '../gtfs_database_importer.dart';
import '../confirmed_route_fares.dart';
import 'app_database.dart';

Future<void> seedDatabase(AppDatabase db) async {
  final dataset = await GtfsDataset.load();

  final gtfsRouteIds = dataset.routes
      .expand(
        (corridor) => ['anbessa_${corridor.id}', 'minibus_${corridor.id}'],
      )
      .toSet();

  final legacyRouteIds = sampleRoutes.map((route) => route.id).toSet();
  final gtfsStopIds = dataset.routes
      .expand((corridor) => corridor.stops.map((stop) => stop.id))
      .toSet();
  final legacyStopIds = sampleStops.map((stop) => stop.id).toSet();
  final confirmedFares = await loadConfirmedRouteFares(dataset);
  final verifiedFares = {for (final fare in confirmedFares) fare.routeId: fare};

  await db.transaction(() async {
    final existingStops = await db.select(db.stops).get();
    final existingRoutes = await db.select(db.busRoutes).get();
    final existingRouteStops = await db.select(db.routeStops).get();
    final existingFares = await db.select(db.fares).get();
    final existingShapes = await db.select(db.routeShapePoints).get();

    final isEmpty =
        existingStops.isEmpty &&
        existingRoutes.isEmpty &&
        existingRouteStops.isEmpty &&
        existingFares.isEmpty &&
        existingShapes.isEmpty;

    if (!isEmpty) {
      final existingRouteIds = existingRoutes.map((route) => route.id).toSet();

      final hasLegacyRoutes = existingRouteIds.any(legacyRouteIds.contains);
      final hasGtfsRoutes = existingRouteIds.any(gtfsRouteIds.contains);

      final knownRouteIds = {...legacyRouteIds, ...gtfsRouteIds};
      final knownStopIds = {...legacyStopIds, ...gtfsStopIds};

      if (!existingRouteIds.every(knownRouteIds.contains) ||
          !existingStops.every((stop) => knownStopIds.contains(stop.id)) ||
          !existingRouteStops.every(
            (item) =>
                knownRouteIds.contains(item.routeId) &&
                knownStopIds.contains(item.stopId),
          ) ||
          !existingFares.every((fare) {
            if (legacyRouteIds.contains(fare.routeId)) return true;
            final expected = verifiedFares[fare.routeId];
            return expected != null &&
                fare.fromStopId == expected.fromStopId &&
                fare.toStopId == expected.toStopId &&
                fare.amountEtb == expected.amountEtb &&
                fare.checkedOn.isAtSameMomentAs(expected.checkedOn);
          }) ||
          !existingShapes.every(
            (point) => gtfsRouteIds.contains(point.routeId),
          )) {
        throw StateError(
          'The database contains records outside the recognized '
          'legacy and GTFS datasets. No data was modified.',
        );
      }

      final legacyRoutesComplete =
          !hasLegacyRoutes ||
          (legacyRouteIds.every(existingRouteIds.contains) &&
              existingRoutes
                      .where((route) => legacyRouteIds.contains(route.id))
                      .length ==
                  legacyRouteIds.length);

      final gtfsRoutesComplete =
          !hasGtfsRoutes ||
          (gtfsRouteIds.every(existingRouteIds.contains) &&
              existingRoutes
                      .where((route) => gtfsRouteIds.contains(route.id))
                      .length ==
                  gtfsRouteIds.length);

      if ((!hasLegacyRoutes && !hasGtfsRoutes) ||
          !legacyRoutesComplete ||
          !gtfsRoutesComplete) {
        throw StateError(
          'The existing database contains an incomplete recognized '
          'route dataset. No data was modified.',
        );
      }

      // A GTFS-only database must match the complete source exactly.
      // Valid data is left untouched; corrupted data is never silently reset.
      if (hasGtfsRoutes && !hasLegacyRoutes) {
        final expectedStopCount = gtfsStopIds.length;
        final expectedRouteStopCount = dataset.routes.fold<int>(
          0,
          (total, corridor) => total + corridor.stops.length * 2,
        );
        final expectedShapeCount = dataset.routes.fold<int>(
          0,
          (total, corridor) => total + corridor.shapePoints.length * 2,
        );

        var valid =
            existingRoutes.length == gtfsRouteIds.length &&
            existingStops.length == expectedStopCount &&
            existingRouteStops.length == expectedRouteStopCount &&
            existingShapes.length == expectedShapeCount &&
            existingStops
                .map((stop) => stop.id)
                .toSet()
                .containsAll(gtfsStopIds) &&
            gtfsStopIds.containsAll(existingStops.map((stop) => stop.id));

        for (final corridor in dataset.routes) {
          for (final type in ['anbessa', 'minibus']) {
            final routeId = '${type}_${corridor.id}';
            final routeMatches = existingRoutes.where(
              (route) => route.id == routeId,
            );

            if (routeMatches.length != 1) {
              valid = false;
              continue;
            }

            final route = routeMatches.single;
            if (route.name != '${corridor.journey} (${corridor.name})' ||
                route.type != type) {
              valid = false;
            }

            for (final stop in corridor.stops) {
              final stopMatches = existingStops.where(
                (row) => row.id == stop.id,
              );

              if (stopMatches.length != 1) {
                valid = false;
              } else {
                final actual = stopMatches.single;
                if (actual.name != stop.name ||
                    actual.latitude != stop.latitude ||
                    actual.longitude != stop.longitude) {
                  valid = false;
                }
              }

              final routeStopMatches = existingRouteStops.where(
                (row) => row.routeId == routeId && row.stopId == stop.id,
              );

              if (routeStopMatches.length != 1 ||
                  routeStopMatches.single.position != stop.sequence) {
                valid = false;
              }
            }

            final actualShapes =
                existingShapes
                    .where((point) => point.routeId == routeId)
                    .toList()
                  ..sort((a, b) => a.position.compareTo(b.position));

            if (actualShapes.length != corridor.shapePoints.length) {
              valid = false;
            } else {
              for (
                var index = 0;
                index < corridor.shapePoints.length;
                index++
              ) {
                if (actualShapes[index].position != index ||
                    actualShapes[index].latitude !=
                        corridor.shapePoints[index].latitude ||
                    actualShapes[index].longitude !=
                        corridor.shapePoints[index].longitude) {
                  valid = false;
                  break;
                }
              }
            }
          }
        }

        if (!valid) {
          throw StateError(
            'The existing GTFS database does not match the expected '
            'dataset. No data was modified.',
          );
        }

        await insertConfirmedRouteFares(
          db,
          confirmedFares,
          existingRouteIds: existingFares.map((fare) => fare.routeId).toSet(),
        );
        return;
      }

      // Validate the legacy dataset before migrating it.
      if (hasLegacyRoutes) {
        final legacyStopsMatch = sampleStops.every((expected) {
          final matches = existingStops
              .where((row) => row.id == expected.id)
              .toList();
          if (matches.length != 1) return false;

          final actual = matches.single;
          return actual.name == expected.name &&
              actual.latitude == expected.latitude &&
              actual.longitude == expected.longitude &&
              actual.isPopular == expected.isPopular;
        });

        final legacyRoutesMatch = sampleRoutes.every((expected) {
          final matches = existingRoutes
              .where((row) => row.id == expected.id)
              .toList();
          if (matches.length != 1) return false;

          final actual = matches.single;
          return actual.name == expected.name &&
              actual.type == expected.type.name;
        });

        final legacyRouteStopsMatch = sampleRouteStops.every((expected) {
          final matches = existingRouteStops
              .where(
                (row) =>
                    row.routeId == expected.routeId &&
                    row.stopId == expected.stopId,
              )
              .toList();
          if (matches.length != 1) return false;

          return matches.single.position == expected.position;
        });

        final legacyFaresMatch = sampleFares.every((expected) {
          final matches = existingFares
              .where(
                (row) =>
                    row.routeId == expected.routeId &&
                    row.fromStopId == expected.fromStopId &&
                    row.toStopId == expected.toStopId,
              )
              .toList();
          if (matches.length != 1) return false;

          final actual = matches.single;
          return actual.amountEtb == expected.amountEtb &&
              actual.checkedOn == expected.checkedOn;
        });

        final legacyStopCount = existingStops
            .where((row) => legacyStopIds.contains(row.id))
            .length;
        final legacyRouteStopCount = existingRouteStops
            .where((row) => legacyRouteIds.contains(row.routeId))
            .length;

        if (!legacyStopsMatch ||
            !legacyRoutesMatch ||
            !legacyRouteStopsMatch ||
            !legacyFaresMatch ||
            legacyStopCount != sampleStops.length ||
            legacyRouteStopCount != sampleRouteStops.length ||
            existingFares
                    .where((fare) => legacyRouteIds.contains(fare.routeId))
                    .length !=
                sampleFares.length) {
          throw StateError(
            'The existing legacy dataset does not match its expected '
            'records. No data was modified.',
          );
        }
      }

      // Cascades remove route stops, route shapes, and fares.
      await db.delete(db.busRoutes).go();
      await db.delete(db.stops).go();
    }

    await importGtfsDatasetInTransaction(db, dataset, fares: confirmedFares);
  });
}

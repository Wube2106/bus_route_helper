import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_dataset.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('imports eight GTFS corridors as sixteen active routes', () async {
    final dataset = await GtfsDataset.load();

    await seedDatabase(database);

    final stops = await database.select(database.stops).get();
    final routes = await database.select(database.busRoutes).get();
    final routeStops = await database.select(database.routeStops).get();
    final fares = await database.select(database.fares).get();
    final shapes = await database.select(database.routeShapePoints).get();

    final expectedStopIds = dataset.routes
        .expand((corridor) => corridor.stops.map((stop) => stop.id))
        .toSet();

    final expectedRouteStopCount = dataset.routes.fold<int>(
      0,
      (total, corridor) => total + corridor.stops.length * 2,
    );

    final expectedShapeCount = dataset.routes.fold<int>(
      0,
      (total, corridor) => total + corridor.shapePoints.length * 2,
    );

    expect(routes, hasLength(16));
    expect(stops.map((stop) => stop.id).toSet(), expectedStopIds);
    expect(routeStops, hasLength(expectedRouteStopCount));
    expect(shapes, hasLength(expectedShapeCount));
    expect(fares, hasLength(16));

    for (final corridor in dataset.routes) {
      final anbessa = routes.singleWhere(
        (route) => route.id == 'anbessa_${corridor.id}',
      );
      final minibus = routes.singleWhere(
        (route) => route.id == 'minibus_${corridor.id}',
      );

      expect(anbessa.name, '${corridor.journey} (${corridor.name})');
      expect(minibus.name, anbessa.name);
      expect(anbessa.type, 'anbessa');
      expect(minibus.type, 'minibus');

      for (final stop in corridor.stops) {
        final imported = stops.singleWhere((item) => item.id == stop.id);

        expect(imported.name, stop.name);
        expect(imported.latitude, stop.latitude);
        expect(imported.longitude, stop.longitude);

        for (final routeId in [anbessa.id, minibus.id]) {
          final importedRouteStop = routeStops.singleWhere(
            (item) => item.routeId == routeId && item.stopId == stop.id,
          );
          expect(importedRouteStop.position, stop.sequence);
        }
      }

      for (final routeId in [anbessa.id, minibus.id]) {
        final importedShapes =
            shapes.where((point) => point.routeId == routeId).toList()
              ..sort((a, b) => a.position.compareTo(b.position));

        expect(importedShapes, hasLength(corridor.shapePoints.length));

        for (var index = 0; index < corridor.shapePoints.length; index++) {
          expect(
            importedShapes[index].latitude,
            corridor.shapePoints[index].latitude,
          );
          expect(
            importedShapes[index].longitude,
            corridor.shapePoints[index].longitude,
          );
        }
      }
    }

    expect(routes.any((route) => route.id.startsWith('r')), isFalse);
  });

  test('does not duplicate records when seeded twice', () async {
    await seedDatabase(database);

    final stopsBefore = await database.select(database.stops).get();
    final routesBefore = await database.select(database.busRoutes).get();
    final routeStopsBefore = await database.select(database.routeStops).get();
    final faresBefore = await database.select(database.fares).get();
    final shapesBefore = await database.select(database.routeShapePoints).get();

    await seedDatabase(database);

    expect(
      await database.select(database.stops).get(),
      hasLength(stopsBefore.length),
    );
    expect(
      await database.select(database.busRoutes).get(),
      hasLength(routesBefore.length),
    );
    expect(
      await database.select(database.routeStops).get(),
      hasLength(routeStopsBefore.length),
    );
    expect(
      await database.select(database.fares).get(),
      hasLength(faresBefore.length),
    );
    expect(
      await database.select(database.routeShapePoints).get(),
      hasLength(shapesBefore.length),
    );
  });
}

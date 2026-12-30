import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_dataset.dart';
import 'package:bus_route_helper/features/routes/data/sample_data.dart';
import 'package:drift/drift.dart' show Value;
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

  test('migrates a complete legacy database to the GTFS dataset', () async {
    await database.batch((batch) {
      batch.insertAll(
        database.stops,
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
        database.busRoutes,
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
        database.routeStops,
        sampleRouteStops
            .map(
              (item) => RouteStopsCompanion.insert(
                routeId: item.routeId,
                stopId: item.stopId,
                position: item.position,
              ),
            )
            .toList(),
      );

      batch.insertAll(
        database.fares,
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

    await seedDatabase(database);

    final dataset = await GtfsDataset.load();
    final routes = await database.select(database.busRoutes).get();
    final stops = await database.select(database.stops).get();
    final fares = await database.select(database.fares).get();
    final routeStops = await database.select(database.routeStops).get();
    final shapes = await database.select(database.routeShapePoints).get();

    final expectedStopIds = dataset.routes
        .expand((corridor) => corridor.stops.map((stop) => stop.id))
        .toSet();

    expect(routes, hasLength(16));
    expect(stops.map((stop) => stop.id).toSet(), expectedStopIds);
    expect(fares, hasLength(16));
    expect(
      routes.every(
        (route) =>
            route.id.startsWith('anbessa_') || route.id.startsWith('minibus_'),
      ),
      isTrue,
    );
    expect(
      routeStops,
      hasLength(
        dataset.routes.fold<int>(
          0,
          (total, corridor) => total + corridor.stops.length * 2,
        ),
      ),
    );
    expect(
      shapes,
      hasLength(
        dataset.routes.fold<int>(
          0,
          (total, corridor) => total + corridor.shapePoints.length * 2,
        ),
      ),
    );
  });
  test('rejects a partially populated database without modifying it', () async {
    await database
        .into(database.stops)
        .insert(
          StopsCompanion.insert(
            id: 'partial-stop',
            name: 'Partial stop',
            latitude: 9.0,
            longitude: 38.0,
          ),
        );

    await expectLater(seedDatabase(database), throwsA(isA<StateError>()));

    expect(await database.select(database.stops).get(), hasLength(1));
    expect(await database.select(database.busRoutes).get(), isEmpty);
    expect(await database.select(database.routeStops).get(), isEmpty);
    expect(await database.select(database.fares).get(), isEmpty);
    expect(await database.select(database.routeShapePoints).get(), isEmpty);
  });

  test('rejects a GTFS database with incorrect stop data', () async {
    final dataset = await GtfsDataset.load();
    await seedDatabase(database);

    final stopId = dataset.routes.first.stops.first.id;

    await (database.update(database.stops)
          ..where((table) => table.id.equals(stopId)))
        .write(const StopsCompanion(name: Value('Incorrect stop name')));

    await expectLater(seedDatabase(database), throwsA(isA<StateError>()));

    final corruptedStop = await (database.select(
      database.stops,
    )..where((table) => table.id.equals(stopId))).getSingle();

    expect(corruptedStop.name, 'Incorrect stop name');
    expect(await database.select(database.busRoutes).get(), hasLength(16));
  });
}

import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:bus_route_helper/features/routes/data/sample_data.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('imports the complete M1 dataset into SQLite', () async {
    await seedDatabase(database);

    final stops = await database.select(database.stops).get();
    final routes = await database.select(database.busRoutes).get();
    final routeStops = await database.select(database.routeStops).get();
    final fares = await database.select(database.fares).get();

    expect(stops.length, sampleStops.length);
    expect(routes.length, sampleRoutes.length);
    expect(routeStops.length, sampleRouteStops.length);
    expect(fares.length, sampleFares.length);

    for (final original in sampleStops) {
      final imported = stops.firstWhere((item) => item.id == original.id);

      expect(imported.name, original.name);
      expect(imported.latitude, original.latitude);
      expect(imported.longitude, original.longitude);
      expect(imported.isPopular, original.isPopular);
    }

    for (final original in sampleRoutes) {
      final imported = routes.firstWhere((item) => item.id == original.id);

      expect(imported.name, original.name);
      expect(imported.type, original.type.name);
    }

    for (final original in sampleRouteStops) {
      final imported = routeStops.firstWhere(
        (item) =>
            item.routeId == original.routeId &&
            item.stopId == original.stopId,
      );

      expect(imported.position, original.position);
    }

    for (final original in sampleFares) {
      final imported = fares.firstWhere(
        (item) =>
            item.routeId == original.routeId &&
            item.fromStopId == original.fromStopId &&
            item.toStopId == original.toStopId,
      );

      expect(imported.amountEtb, original.amountEtb);
      expect(imported.checkedOn.toUtc(), original.checkedOn.toUtc());
    }
  });

  test('does not duplicate records when seeded twice', () async {
    await seedDatabase(database);
    await seedDatabase(database);

    expect((await database.select(database.stops).get()).length, 18);
    expect((await database.select(database.busRoutes).get()).length, 12);
    expect((await database.select(database.routeStops).get()).length, 50);
    expect((await database.select(database.fares).get()).length, 12);
  });
}

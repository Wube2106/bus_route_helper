import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:bus_route_helper/features/routes/data/sample_data.dart';
import 'package:drift/drift.dart' show Value;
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

  test('rejects a partially populated database', () async {
    final stop = sampleStops.first;

    await database
        .into(database.stops)
        .insert(
          StopsCompanion.insert(
            id: stop.id,
            name: stop.name,
            latitude: stop.latitude,
            longitude: stop.longitude,
          ),
        );

    await expectLater(seedDatabase(database), throwsA(isA<StateError>()));

    expect(await database.select(database.stops).get(), hasLength(1));
    expect(await database.select(database.busRoutes).get(), isEmpty);
    expect(await database.select(database.routeStops).get(), isEmpty);
    expect(await database.select(database.fares).get(), isEmpty);
  });

  test('rejects a database with matching counts but incorrect data', () async {
    await seedDatabase(database);

    final stop = sampleStops.first;

    await (database.update(database.stops)
          ..where((table) => table.id.equals(stop.id)))
        .write(StopsCompanion(name: const Value('Incorrect stop name')));

    await expectLater(seedDatabase(database), throwsA(isA<StateError>()));
  });
}

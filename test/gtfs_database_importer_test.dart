import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_dataset.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_database_importer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'imports eight GTFS corridors as sixteen routes with stops and shapes',
    () async {
      final dataset = await GtfsDataset.load();

      await importGtfsDataset(database, dataset);

      final routes = await database.select(database.busRoutes).get();
      final stops = await database.select(database.stops).get();
      final routeStops = await database.select(database.routeStops).get();
      final shapes = await database.select(database.routeShapePoints).get();

      expect(routes, hasLength(16));
      expect(routes.where((r) => r.type == 'anbessa'), hasLength(8));
      expect(routes.where((r) => r.type == 'minibus'), hasLength(8));

      expect(stops, isNotEmpty);
      expect(routeStops, isNotEmpty);
      expect(shapes, isNotEmpty);

      for (final route in routes) {
        expect(
          routeStops.where((item) => item.routeId == route.id),
          isNotEmpty,
          reason: 'Route ${route.id} must have stops.',
        );
        expect(
          shapes.where((point) => point.routeId == route.id),
          isNotEmpty,
          reason: 'Route ${route.id} must have geometry.',
        );
      }
    },
  );
}

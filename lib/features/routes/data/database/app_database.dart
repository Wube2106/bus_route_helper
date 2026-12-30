import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'bus_routes_table.dart';
import 'fares_table.dart';
import 'route_stops_table.dart';
import 'route_shape_points_table.dart';
import 'stops_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Stops, BusRoutes, RouteStops, Fares, RouteShapePoints])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
    : super(
        driftDatabase(
          name: 'bus_route_helper',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await migrator.createTable(routeShapePoints);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

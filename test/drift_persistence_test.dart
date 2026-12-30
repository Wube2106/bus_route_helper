import 'dart:io';

import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/drift_route_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'bus_route_helper_test_',
    );

    database = AppDatabase.forTesting(
      NativeDatabase(
        File('${tempDirectory.path}${Platform.pathSeparator}routes.sqlite'),
      ),
    );
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('keeps route data after closing and reopening SQLite', () async {
    await database
        .into(database.stops)
        .insert(
          StopsCompanion.insert(
            id: 'mexico',
            name: 'Mexico Station',
            latitude: 9.00417,
            longitude: 38.753251,
            isPopular: const Value(true),
          ),
        );

    await database.close();

    database = AppDatabase.forTesting(
      NativeDatabase(
        File('${tempDirectory.path}${Platform.pathSeparator}routes.sqlite'),
      ),
    );

    final repository = DriftRouteRepository(database);
    final restoredStop = await repository.stopById('mexico');

    expect(restoredStop, isNotNull);
    expect(restoredStop?.name, 'Mexico Station');
    expect(restoredStop?.isPopular, isTrue);
  });
}

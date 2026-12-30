import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Riverpod can retrieve popular stops through Drift', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());

    await database
        .into(database.stops)
        .insert(
          StopsCompanion.insert(
            id: 'node/10911725505',
            name: 'Ayer Tena',
            latitude: 9.0100,
            longitude: 38.7500,
            isPopular: const Value(true),
          ),
        );

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        routeRepositoryProvider.overrideWith(
          (ref) => ref.watch(driftRouteRepositoryProvider),
        ),
      ],
    );

    try {
      final result = await container.read(popularStopsProvider.future);

      expect(result, hasLength(1));
      expect(result.single.id, 'node/10911725505');
      expect(result.single.name, 'Ayer Tena');
    } finally {
      container.dispose();
      await database.close();
    }
  });
}

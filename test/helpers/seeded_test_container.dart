import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ProviderContainer> makeSeededContainer() async {
  final database = AppDatabase.forTesting(NativeDatabase.memory());

  try {
    await seedDatabase(database);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
      ],
    );

    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    return container;
  } catch (_) {
    await database.close();
    rethrow;
  }
}

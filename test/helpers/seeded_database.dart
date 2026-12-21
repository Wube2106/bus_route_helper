import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:drift/native.dart';

Future<AppDatabase> createSeededTestDatabase() async {
  final database = AppDatabase.forTesting(NativeDatabase.memory());

  try {
    await seedDatabase(database);
    return database;
  } catch (_) {
    await database.close();
    rethrow;
  }
}

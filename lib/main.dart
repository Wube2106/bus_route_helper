import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router.dart';
import 'features/routes/data/database/app_database.dart';
import 'features/routes/data/database/database_seeder.dart';
import 'features/routes/presentation/providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final database = AppDatabase();

  try {
    await seedDatabase(database);
  } catch (_) {
    await database.close();
    rethrow;
  }

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          ref.onDispose(() {
            database.close();
          });
          return database;
        }),
      ],
      child: const BusRouteHelperApp(),
    ),
  );
}

class BusRouteHelperApp extends StatelessWidget {
  const BusRouteHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Bus Route Helper',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B6B3A),
        ),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}

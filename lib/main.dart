import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router.dart';
import 'features/preferences/data/shared_preferences_repository.dart';
import 'features/preferences/domain/preferences_repository.dart';
import 'features/preferences/presentation/preferences_bootstrap.dart';
import 'features/preferences/presentation/preferences_providers.dart';
import 'features/routes/data/database/app_database.dart';
import 'features/routes/data/database/database_seeder.dart';
import 'features/routes/presentation/providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final sharedPreferences = await SharedPreferences.getInstance();
  final PreferencesRepository preferencesRepository =
      SharedPreferencesRepository(sharedPreferences);

  final bootstrap = PreferencesBootstrap(
    lastSearch: await preferencesRepository.readLastSearch(),
    transportFilter: await preferencesRepository.readTransportFilter(),
    aiConsent: await preferencesRepository.readAiConsent(),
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
        preferencesRepositoryProvider.overrideWithValue(
          preferencesRepository,
        ),
        preferencesBootstrapProvider.overrideWithValue(bootstrap),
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

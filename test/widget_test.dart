import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/seeded_database.dart';

class _SignedOutAuthNotifier extends AuthNotifier {
  @override
  AppUser? build() => null;
}

void main() {
  testWidgets('app starts on the Home screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    final preferencesRepository = SharedPreferencesRepository(
      sharedPreferences,
    );

    final database = (await tester.runAsync(createSeededTestDatabase))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authStateProvider.overrideWith(_SignedOutAuthNotifier.new),
          preferencesRepositoryProvider.overrideWithValue(
            preferencesRepository,
          ),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
        ],
        child: const BusRouteHelperApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Where are you going today?'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });

  testWidgets('Home screen supports 200 percent text scaling', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    final preferencesRepository = SharedPreferencesRepository(
      sharedPreferences,
    );
    final database = (await tester.runAsync(createSeededTestDatabase))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authStateProvider.overrideWith(_SignedOutAuthNotifier.new),
          preferencesRepositoryProvider.overrideWithValue(
            preferencesRepository,
          ),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
        ],
        child: const BusRouteHelperApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Where are you going today?'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });
}

import 'dart:io';

import 'package:bus_route_helper/features/compare/domain/suggestion_service.dart';
import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_screen.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_view_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/suggestion_controller.dart';
import 'package:bus_route_helper/features/compare/presentation/suggestion_providers.dart';
import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/database/database_seeder.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/saved/domain/saved_route.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_providers.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_view_providers.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_screen.dart';
import 'package:bus_route_helper/features/search/presentation/results_screen.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/seeded_database.dart';

class _SignedIn extends AuthNotifier {
  @override
  AppUser? build() => const AppUser(uid: 'test', email: 'test@example.com');
}

class _Journey extends JourneyQueryNotifier {
  @override
  JourneyQuery build() => (fromId: 'node/7080440208', toId: 'node/7080440203');
}

class _Saved extends SavedRoutesNotifier {
  @override
  Future<List<SavedRoute>> build() async => [
    SavedRoute(
      routeId: 'anbessa_gtfs_10466290',
      boardStopId: 'node/7080440208',
      alightStopId: 'node/7080440203',
      createdAt: DateTime(2026, 12, 30),
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('results, comparison and saved screens display recorded fares', (
    tester,
  ) async {
    final db = (await tester.runAsync(createSeededTestDatabase))!;
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        preferencesBootstrapProvider.overrideWithValue(
          const PreferencesBootstrap(lastSearch: null, transportFilter: null),
        ),
        journeyQueryProvider.overrideWith(_Journey.new),
        authStateProvider.overrideWith(_SignedIn.new),
        savedRoutesProvider.overrideWith(_Saved.new),
      ],
    );
    await tester.runAsync(() async {
      await container.read(journeyResultsProvider.future);
      await container.read(routeFareProvider('anbessa_gtfs_10466290').future);
      await container.read(routeFareProvider('minibus_gtfs_10466290').future);
    });
    Future<void> show(Widget screen) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(const ResultsScreen());
    expect(find.textContaining('ETB 20'), findsOneWidget);
    expect(find.textContaining('ETB 40'), findsOneWidget);
    container.read(compareSelectionProvider.notifier)
      ..toggle('anbessa_gtfs_10466290')
      ..toggle('minibus_gtfs_10466290');
    await tester.runAsync(() => container.read(compareEntriesProvider.future));
    await show(const CompareScreen());
    expect(find.textContaining('ETB 20'), findsOneWidget);
    expect(find.textContaining('ETB 40'), findsOneWidget);
    await tester.runAsync(() => container.read(savedEntriesProvider.future));
    await show(const SavedScreen());
    expect(find.textContaining('ETB 20'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.runAsync(db.close);
  });

  test('confirmed fares survive reopening and feed comparison, suggestions and saved entries', () async {
    final dir = await Directory.systemTemp.createTemp('bus_fare_test_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/routes.sqlite');
    var db = AppDatabase.forTesting(NativeDatabase(file));
    await seedDatabase(db);
    await db.close();
    db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    await seedDatabase(db);
    await seedDatabase(db);
    final rows = await db.select(db.fares).get();
    expect(rows, hasLength(16));
    final amounts = {
      'gtfs_15912956': (15, 30),
      'gtfs_10466290': (20, 40),
      'gtfs_10534848': (20, 40),
      'gtfs_16815552': (15, 30),
      'gtfs_15910286': (20, 40),
      'gtfs_15877451': (25, 50),
      'gtfs_16088619': (15, 30),
      'gtfs_15902171': (15, 20),
    };
    for (final entry in amounts.entries) {
      expect(
        rows.singleWhere((r) => r.routeId == 'anbessa_${entry.key}').amountEtb,
        entry.value.$1,
      );
      expect(
        rows.singleWhere((r) => r.routeId == 'minibus_${entry.key}').amountEtb,
        entry.value.$2,
      );
    }
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedPreferencesRepository(
      await SharedPreferences.getInstance(),
    );
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        preferencesRepositoryProvider.overrideWithValue(prefs),
        preferencesBootstrapProvider.overrideWithValue(
          const PreferencesBootstrap(lastSearch: null, transportFilter: null),
        ),
        savedRoutesProvider.overrideWith(_Saved.new),
      ],
    );
    addTearDown(container.dispose);
    container.read(journeyQueryProvider.notifier)
      ..setFrom('node/7080440208')
      ..setTo('node/7080440203');
    final results = await container.read(journeyResultsProvider.future);
    expect(results, hasLength(4));
    final selection = container.read(compareSelectionProvider.notifier);
    selection
      ..toggle('anbessa_gtfs_10466290')
      ..toggle('minibus_gtfs_10466290');
    final entries = await container.read(compareEntriesProvider.future);
    expect(entries.map((e) => e.fare?.amountEtb), [20, 40]);
    container.read(preferenceProvider.notifier).select(Preference.cheapest);
    await container.read(suggestionControllerProvider.notifier).request();
    final suggestion = container
        .read(suggestionControllerProvider)
        .requireValue!;
    expect(suggestion.routeId, 'anbessa_gtfs_10466290');
    expect(suggestion.reason, contains('ETB 20'));
    final saved = await container.read(savedEntriesProvider.future);
    expect(saved.single.fare?.amountEtb, 20);
    container.read(journeyQueryProvider.notifier).setTo('node/7080440206');
    expect(
      await container.read(routeFareProvider('anbessa_gtfs_10466290').future),
      isNull,
    );
  });
}

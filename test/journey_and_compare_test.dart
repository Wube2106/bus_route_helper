import 'package:bus_route_helper/features/compare/presentation/compare_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_view_providers.dart';
import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/data/drift_route_repository.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/seeded_database.dart';

Future<ProviderContainer> makeContainer() async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final preferencesRepository = SharedPreferencesRepository(preferences);
  final database = await createSeededTestDatabase();

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      routeRepositoryProvider.overrideWith(
        (ref) => DriftRouteRepository(database),
      ),
      preferencesRepositoryProvider.overrideWithValue(preferencesRepository),
      preferencesBootstrapProvider.overrideWithValue(
        const PreferencesBootstrap(lastSearch: null, transportFilter: null),
      ),
    ],
  );

  addTearDown(() async {
    container.dispose();
    await database.close();
  });

  return container;
}

void choose(ProviderContainer container, String from, String to) {
  container.read(journeyQueryProvider.notifier)
    ..setFrom(from)
    ..setTo(to);
}

Future<List<String>> resultIds(ProviderContainer container) async {
  final routes = await container.read(journeyResultsProvider.future);
  return routes.map((route) => route.id).toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Journey search', () {
    test('returns no results before selecting a journey', () async {
      final container = await makeContainer();

      expect(await resultIds(container), isEmpty);
    });

    test('finds routes from Mexico to Megenagna', () async {
      final container = await makeContainer();
      choose(container, 'node/7080440208', 'node/7080440203');

      expect(await resultIds(container), [
        'anbessa_gtfs_10466290',
        'anbessa_gtfs_15912956',
        'minibus_gtfs_10466290',
        'minibus_gtfs_15912956',
      ]);
    });

    test('does not find a reverse route absent from GTFS', () async {
      final container = await makeContainer();
      choose(container, 'node/7080440203', 'node/7080440208');

      expect(await resultIds(container), isEmpty);
    });

    test('finds two routes from Mexico to Ayer Tena', () async {
      final container = await makeContainer();
      choose(container, 'node/10902267327', 'node/10911725505');

      expect(await resultIds(container), [
        'anbessa_gtfs_15877451',
        'minibus_gtfs_15877451',
      ]);
    });
  });

  group('Transport type filter', () {
    test('filters results to Minibus routes', () async {
      final container = await makeContainer();
      choose(container, 'node/7080440208', 'node/7080440203');

      container.read(typeFilterProvider.notifier).select(TransportType.minibus);

      expect(await resultIds(container), [
        'minibus_gtfs_10466290',
        'minibus_gtfs_15912956',
      ]);
    });

    test('filters results to Anbessa routes', () async {
      final container = await makeContainer();
      choose(container, 'node/7080440208', 'node/7080440203');

      container.read(typeFilterProvider.notifier).select(TransportType.anbessa);

      expect(await resultIds(container), [
        'anbessa_gtfs_10466290',
        'anbessa_gtfs_15912956',
      ]);
    });

    test('shows all routes when the filter is cleared', () async {
      final container = await makeContainer();
      choose(container, 'node/7080440208', 'node/7080440203');

      container.read(typeFilterProvider.notifier).select(null);

      expect(await resultIds(container), [
        'anbessa_gtfs_10466290',
        'anbessa_gtfs_15912956',
        'minibus_gtfs_10466290',
        'minibus_gtfs_15912956',
      ]);
    });
  });

  group('Fare lookup', () {
    test('returns the correct fares for the selected journey', () async {
      final container = await makeContainer();
      choose(container, 'node/7080440208', 'node/7080440203');

      final anbessa = await container.read(
        routeFareProvider('anbessa_gtfs_10466290').future,
      );
      final minibus = await container.read(
        routeFareProvider('minibus_gtfs_10466290').future,
      );

      expect(anbessa?.amountEtb, 20);
      expect(minibus?.amountEtb, 40);
    });

    test('returns no fare before a journey is selected', () async {
      final container = await makeContainer();

      final fare = await container.read(
        routeFareProvider('anbessa_gtfs_10466290').future,
      );

      expect(fare, isNull);
    });
  });

  group('Compare selection', () {
    test('adds and removes a route from comparison', () async {
      final container = await makeContainer();
      final selection = container.read(compareSelectionProvider.notifier);

      selection.toggle('anbessa_gtfs_10466290');
      expect(container.read(compareSelectionProvider), [
        'anbessa_gtfs_10466290',
      ]);

      selection.toggle('anbessa_gtfs_10466290');
      expect(container.read(compareSelectionProvider), isEmpty);
    });

    test('ignores a third route until one of the two is removed', () async {
      final container = await makeContainer();
      final selection = container.read(compareSelectionProvider.notifier);

      selection
        ..toggle('anbessa_gtfs_10466290')
        ..toggle('minibus_gtfs_10466290')
        ..toggle('anbessa_gtfs_15877451');

      expect(container.read(compareSelectionProvider), [
        'anbessa_gtfs_10466290',
        'minibus_gtfs_10466290',
      ]);

      selection
        ..toggle('anbessa_gtfs_10466290')
        ..toggle('anbessa_gtfs_15877451');

      expect(container.read(compareSelectionProvider), [
        'minibus_gtfs_10466290',
        'anbessa_gtfs_15877451',
      ]);
    });
    test(
      'compares stop counts and confirmed fares for Ayer Tena routes',
      () async {
        final container = await makeContainer();
        choose(container, 'node/10902267327', 'node/10911725505');
        await resultIds(container);

        final selection = container.read(compareSelectionProvider.notifier);
        selection
          ..toggle('anbessa_gtfs_15877451')
          ..toggle('minibus_gtfs_15877451');

        final entries = await container.read(compareEntriesProvider.future);
        expect(entries.map((entry) => entry.route.id).toList(), [
          'anbessa_gtfs_15877451',
          'minibus_gtfs_15877451',
        ]);
        expect(entries.map((entry) => entry.stopCount).toList(), [7, 7]);
        expect(entries.map((entry) => entry.fare?.amountEtb).toList(), [
          25,
          50,
        ]);
      },
    );
    test('clears previous selections when the journey changes', () async {
      final container = await makeContainer();

      choose(container, 'node/7080440208', 'node/7080440203');
      await resultIds(container);

      final selection = container.read(compareSelectionProvider.notifier);
      selection
        ..toggle('anbessa_gtfs_10466290')
        ..toggle('minibus_gtfs_10466290');

      expect(container.read(compareSelectionProvider), [
        'anbessa_gtfs_10466290',
        'minibus_gtfs_10466290',
      ]);

      choose(container, 'node/10902267327', 'node/10911725505');

      expect(await resultIds(container), [
        'anbessa_gtfs_15877451',
        'minibus_gtfs_15877451',
      ]);
      expect(container.read(compareSelectionProvider), isEmpty);
    });
  });
}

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
        const PreferencesBootstrap(
          lastSearch: null,
          transportFilter: null,
          aiConsent: null,
        ),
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
  group('Journey search', () {
    test('returns no results before selecting a journey', () async {
      final container = await makeContainer();

      expect(await resultIds(container), isEmpty);
    });

    test('finds routes from Mexico to Megenagna', () async {
      final container = await makeContainer();
      choose(container, 'mexico', 'megenagna');

      expect(await resultIds(container), ['r1', 'r7']);
    });

    test('finds routes for the reverse direction', () async {
      final container = await makeContainer();
      choose(container, 'megenagna', 'mexico');

      expect(await resultIds(container), ['r1', 'r7']);
    });

    test('finds four routes from Mexico to Ayertena', () async {
      final container = await makeContainer();
      choose(container, 'mexico', 'ayertena');

      expect(await resultIds(container), ['r5', 'r6', 'r11', 'r12']);
    });
  });

  group('Transport type filter', () {
    test('filters results to Minibus routes', () async {
      final container = await makeContainer();
      choose(container, 'mexico', 'megenagna');

      container.read(typeFilterProvider.notifier).select(TransportType.minibus);

      expect(await resultIds(container), ['r7']);
    });

    test('filters results to Anbessa routes', () async {
      final container = await makeContainer();
      choose(container, 'mexico', 'megenagna');

      container.read(typeFilterProvider.notifier).select(TransportType.anbessa);

      expect(await resultIds(container), ['r1']);
    });

    test('shows all routes when the filter is cleared', () async {
      final container = await makeContainer();
      choose(container, 'mexico', 'megenagna');

      container.read(typeFilterProvider.notifier).select(null);

      expect(await resultIds(container), ['r1', 'r7']);
    });
  });

  group('Fare lookup', () {
    test('returns the correct fares for the selected journey', () async {
      final container = await makeContainer();
      choose(container, 'mexico', 'megenagna');

      final anbessa = await container.read(routeFareProvider('r1').future);
      final minibus = await container.read(routeFareProvider('r7').future);

      expect(anbessa?.amountEtb, 20);
      expect(minibus?.amountEtb, 30);
    });

    test('returns no fare before a journey is selected', () async {
      final container = await makeContainer();

      final fare = await container.read(routeFareProvider('r1').future);

      expect(fare, isNull);
    });
  });

  group('Compare selection', () {
    test('adds and removes a route from comparison', () async {
      final container = await makeContainer();
      final selection = container.read(compareSelectionProvider.notifier);

      selection.toggle('r1');
      expect(container.read(compareSelectionProvider), ['r1']);

      selection.toggle('r1');
      expect(container.read(compareSelectionProvider), isEmpty);
    });

    test('ignores a third route until one of the two is removed', () async {
      final container = await makeContainer();
      final selection = container.read(compareSelectionProvider.notifier);

      selection
        ..toggle('r1')
        ..toggle('r7')
        ..toggle('r5');

      expect(container.read(compareSelectionProvider), ['r1', 'r7']);

      selection
        ..toggle('r1')
        ..toggle('r5');

      expect(container.read(compareSelectionProvider), ['r7', 'r5']);
    });
    test('compares correct stop counts and fares for all Ayertena routes', () async {
      final container = await makeContainer();
      choose(container, 'mexico', 'ayertena');
      await resultIds(container);

      final selection = container.read(compareSelectionProvider.notifier);
      selection
        ..toggle('r5')
        ..toggle('r6');

      var entries = await container.read(compareEntriesProvider.future);
      expect(entries.map((entry) => entry.route.id).toList(), ['r5', 'r6']);
      expect(entries.map((entry) => entry.stopCount).toList(), [4, 5]);
      expect(entries.map((entry) => entry.fareEtb).toList(), [20, 25]);

      selection.clear();
      selection
        ..toggle('r11')
        ..toggle('r12');

      entries = await container.read(compareEntriesProvider.future);
      expect(entries.map((entry) => entry.route.id).toList(), ['r11', 'r12']);
      expect(entries.map((entry) => entry.stopCount).toList(), [4, 5]);
      expect(entries.map((entry) => entry.fareEtb).toList(), [40, 50]);
    });
    test('clears previous selections when the journey changes', () async {
      final container = await makeContainer();

      choose(container, 'mexico', 'megenagna');
      await resultIds(container);

      final selection = container.read(compareSelectionProvider.notifier);
      selection
        ..toggle('r1')
        ..toggle('r7');

      expect(container.read(compareSelectionProvider), ['r1', 'r7']);

      choose(container, 'mexico', 'ayertena');

      expect(await resultIds(container), ['r5', 'r6', 'r11', 'r12']);
      expect(container.read(compareSelectionProvider), isEmpty);
    });
  });
}

import 'package:bus_route_helper/features/routes/data/passenger_stations.dart';
import 'package:bus_route_helper/features/routes/data/drift_route_repository.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:bus_route_helper/features/search/presentation/stop_dropdown_entries.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_view_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/suggestion_controller.dart';
import 'package:bus_route_helper/features/compare/domain/suggestion_service.dart';
import 'package:bus_route_helper/features/compare/presentation/suggestion_providers.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/map/presentation/route_map_geometry.dart';
import 'package:bus_route_helper/features/saved/domain/saved_route.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_providers.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_view_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/seeded_database.dart';

class _MexicoQuery extends JourneyQueryNotifier {
  @override
  JourneyQuery build() => (fromId: 'node/7080440208', toId: 'node/7080440203');
}

class _SavedKrk extends SavedRoutesNotifier {
  @override
  Future<List<SavedRoute>> build() async => [
    SavedRoute(
      routeId: 'minibus_gtfs_15912956',
      boardStopId: 'node/10932115667',
      alightStopId: 'node/10929412719',
      createdAt: DateTime.utc(2026, 12, 30),
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'popular destinations resolve to real stops and supported journeys',
    () async {
      final db = await createSeededTestDatabase();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          routeRepositoryProvider.overrideWith(
            (ref) => ref.watch(driftRouteRepositoryProvider),
          ),
        ],
      );
      addTearDown(container.dispose);
      final stops = await container.read(popularStopsProvider.future);
      expect(stops.map((s) => popularPassengerStops[s.id]), [
        'Ayertena',
        'Megenagna',
        'Bole',
        'Shiromeda',
      ]);
      final repository = container.read(routeRepositoryProvider);
      final origins = [
        'node/10902267327',
        'node/7080440208',
        'node/11412861796',
        'node/10766121866',
      ];
      for (var i = 0; i < stops.length; i++) {
        expect(
          await findPassengerRoutes(
            repository,
            fromId: origins[i],
            toId: stops[i].id,
          ),
          isNotEmpty,
        );
      }
    },
  );

  test(
    'reviewed groups preserve physical stops and original route data',
    () async {
      final db = await createSeededTestDatabase();
      addTearDown(db.close);
      final repository = DriftRouteRepository(db);
      final stops = await repository.searchStops('');
      expect(stops, hasLength(52));
      final entries = stopDropdownEntries(stops);
      expect(entries, hasLength(50));
      expect(
        entries.where((e) => e.label.contains(RegExp(r'\d+\.\d+'))),
        isEmpty,
      );
      expect(
        entries.map((e) => e.value),
        containsAll([
          'node/11412861796',
          'node/10902267327',
          'node/7080440204',
          'node/10932115661',
          'node/7105584908',
          'node/7041071480',
          'node/10926094675',
        ]),
      );
      final routes = await repository.findRoutes(
        boardStopId: 'node/10932115667',
        alightStopId: 'node/10929412719',
      );
      expect(routes.map((r) => r.id), contains('anbessa_gtfs_15912956'));
      final routeStops = await repository.stopsOfRoute('anbessa_gtfs_15912956');
      expect(routeStops.first.id, 'node/10932115667');
      expect(routeStops.last.id, 'node/10929412719');
      expect(
        (await repository.stopsOfRoute('anbessa_gtfs_10466290')).first.id,
        'node/7080440208',
      );
      expect(
        await repository.findRoutes(
          boardStopId: 'node/10932115667',
          alightStopId: 'node/7080440208',
        ),
        isEmpty,
      );
    },
  );

  test(
    'one Mexico selection resolves both routes and their own fares',
    () async {
      final db = await createSeededTestDatabase();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          routeRepositoryProvider.overrideWith(
            (ref) => ref.watch(driftRouteRepositoryProvider),
          ),
          journeyQueryProvider.overrideWith(_MexicoQuery.new),
          savedRoutesProvider.overrideWith(_SavedKrk.new),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
        ],
      );
      addTearDown(container.dispose);
      // Use a query override in the helper below to avoid writing user preferences.
      final repository = container.read(routeRepositoryProvider);
      final routes = await findPassengerRoutes(
        repository,
        fromId: 'node/7080440208',
        toId: 'node/7080440203',
      );
      expect(routes.map((r) => r.id).toSet(), {
        'anbessa_gtfs_10466290',
        'minibus_gtfs_10466290',
        'anbessa_gtfs_15912956',
        'minibus_gtfs_15912956',
      });
      final expected = {
        'anbessa_gtfs_10466290': 20.0,
        'minibus_gtfs_10466290': 40.0,
        'anbessa_gtfs_15912956': 15.0,
        'minibus_gtfs_15912956': 30.0,
      };
      expect(await container.read(journeyResultsProvider.future), hasLength(4));
      for (final route in routes) {
        final resolved = (await resolveRouteJourney(
          repository,
          routeId: route.id,
          fromId: 'node/7080440208',
          toId: 'node/7080440203',
        ))!;
        final krk = route.id.contains('15912956');
        expect(resolved.fromId, krk ? 'node/10932115667' : 'node/7080440208');
        expect(resolved.toId, krk ? 'node/10929412719' : 'node/7080440203');
        final fare = await repository.fareFor(
          routeId: route.id,
          fromStopId: resolved.fromId,
          toStopId: resolved.toId,
        );
        expect(fare?.amountEtb, expected[route.id]);
        expect(
          (await container.read(routeFareProvider(route.id).future))?.amountEtb,
          expected[route.id],
        );
      }
      container.read(compareSelectionProvider.notifier)
        ..toggle('anbessa_gtfs_10466290')
        ..toggle('minibus_gtfs_15912956');
      final compared = await container.read(compareEntriesProvider.future);
      expect(compared.map((e) => e.fare?.amountEtb), [20.0, 30.0]);
      container.read(preferenceProvider.notifier).select(Preference.cheapest);
      await container.read(suggestionControllerProvider.notifier).request();
      expect(
        container.read(suggestionControllerProvider).requireValue!.routeId,
        'anbessa_gtfs_10466290',
      );
      final saved = (await container.read(savedEntriesProvider.future)).single;
      expect(saved.fare?.amountEtb, 30);
      expect(saved.saved.boardStopId, 'node/10932115667');
      final partialKrk = (await resolveRouteJourney(
        repository,
        routeId: 'minibus_gtfs_15912956',
        fromId: 'node/7080440208',
        toId: 'node/10932115661',
      ))!;
      expect(partialKrk.fromId, 'node/10932115667');
      final geometry = routeMapGeometry(
        stops: await repository.stopsOfRoute('minibus_gtfs_15912956'),
        shapePoints: await repository.shapePointsOfRoute(
          'minibus_gtfs_15912956',
        ),
        boardStopId: partialKrk.fromId,
        alightStopId: partialKrk.toId,
      );
      expect(geometry.points.length, greaterThan(1));
      expect(geometry.incomplete, isFalse);
      expect(
        await findPassengerRoutes(
          repository,
          fromId: 'node/7080440203',
          toId: 'node/7080440208',
        ),
        isEmpty,
      );
      expect(
        await findPassengerRoutes(
          repository,
          fromId: 'node/11412861796',
          toId: 'node/7080440203',
        ),
        isEmpty,
      );
      final partial = await resolveRouteJourney(
        repository,
        routeId: 'anbessa_gtfs_10466290',
        fromId: 'node/7080440208',
        toId: 'node/7080440204',
      );
      expect(
        await repository.fareFor(
          routeId: 'anbessa_gtfs_10466290',
          fromStopId: partial!.fromId,
          toStopId: partial.toId,
        ),
        isNull,
      );
    },
  );
}

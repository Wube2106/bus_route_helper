import 'dart:convert';

import 'package:bus_route_helper/features/routes/data/gtfs_dataset.dart';
import 'package:bus_route_helper/features/routes/data/remote/route_api_data_source.dart';
import 'package:bus_route_helper/features/routes/data/rest_route_repository.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/seeded_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('active repository uses all validated GTFS records even with a stale REST provider', () async {
    final database = await createSeededTestDatabase();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        restRouteRepositoryProvider.overrideWith(
          (ref) => throw StateError('Stale REST used'),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });
    final dataset = await GtfsDataset.load();
    final repository = container.read(routeRepositoryProvider);
    expect(repository, same(container.read(driftRouteRepositoryProvider)));
    final stops = await repository.searchStops('');
    final expectedIds = {
      for (final corridor in dataset.routes)
        for (final stop in corridor.stops) stop.id,
    };
    expect(stops.map((s) => s.id).toSet(), expectedIds);
    expect(stops, hasLength(52));
    final routeRows = await database.select(database.busRoutes).get();
    final stopRows = await database.select(database.routeStops).get();
    expect(routeRows, hasLength(16));
    expect(stopRows, hasLength(114));
    for (final corridor in dataset.routes) {
      final ordered = corridor.stops.toList()
        ..sort((a, b) => a.sequence.compareTo(b.sequence));
      for (final type in ['anbessa', 'minibus']) {
        final id = '${type}_${corridor.id}';
        final route = await repository.routeById(id);
        expect(route?.name, '${corridor.journey} (${corridor.name})');
        expect(route?.type.name, type);
        expect(
          (await repository.stopsOfRoute(id)).map((s) => s.id),
          ordered.map((s) => s.id),
        );
        final positions = {
          for (final row in stopRows.where((r) => r.routeId == id))
            row.stopId: row.position,
        };
        expect(positions, {for (final stop in ordered) stop.id: stop.sequence});
      }
    }
  });

  test(
    'REST contract matches local stop search and journey sequences',
    () async {
      final database = await createSeededTestDatabase();
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      final local = container.read(routeRepositoryProvider);
      final stops = await local.searchStops('');
      final dataset = await GtfsDataset.load();
      final routes =
          [
            for (final corridor in dataset.routes)
              for (final type in ['anbessa', 'minibus'])
                {
                  'id': '${type}_${corridor.id}',
                  'name': '${corridor.journey} (${corridor.name})',
                  'type': type,
                  'stopIds':
                      (corridor.stops.toList()
                            ..sort((a, b) => a.sequence.compareTo(b.sequence)))
                          .map((s) => s.id)
                          .toList(),
                },
          ]..sort((a, b) {
            final type = (a['type'] as String).compareTo(b['type'] as String);
            return type != 0
                ? type
                : (a['id'] as String).compareTo(b['id'] as String);
          });
      final stopById = {for (final stop in stops) stop.id: stop};
      Map<String, dynamic> stopJson(String id) {
        final stop = stopById[id]!;
        return {
          'id': id,
          'name': stop.name,
          'latitude': stop.latitude,
          'longitude': stop.longitude,
          'isPopular': stop.isPopular,
        };
      }

      final client = MockClient((request) async {
        final path = request.url.path;
        if (path == '/stops') {
          final query = (request.url.queryParameters['query'] ?? '')
              .trim()
              .toLowerCase();
          return http.Response(
            jsonEncode({
              'items': [
                for (final stop in stops)
                  if (stop.name.toLowerCase().contains(query))
                    stopJson(stop.id),
              ],
            }),
            200,
          );
        }
        if (path == '/routes') {
          return http.Response(jsonEncode({'items': routes}), 200);
        }
        final route = routes.firstWhere((r) => r['id'] == path.split('/').last);
        final corridor = dataset.routes.firstWhere(
          (c) =>
              route['id'] == 'anbessa_${c.id}' ||
              route['id'] == 'minibus_${c.id}',
        );
        return http.Response(
          jsonEncode({
            ...route,
            'stops': [
              for (final stop in corridor.stops)
                {...stopJson(stop.id), 'position': stop.sequence},
            ],
            'fares': [],
          }),
          200,
        );
      });
      addTearDown(client.close);
      final remote = RestRouteRepository(
        RouteApiDataSource(client: client, baseUrl: 'http://localhost'),
      );
      for (final query in ['', 'MeXiCo', '%', 'Megenagna']) {
        expect(
          (await remote.searchStops(query)).map((s) => s.id).toSet(),
          (await local.searchStops(query)).map((s) => s.id).toSet(),
        );
      }
      final corridor = dataset.routes.firstWhere((c) => c.stops.length >= 3);
      final ordered = corridor.stops.toList()
        ..sort((a, b) => a.sequence.compareTo(b.sequence));
      for (final endpoints in [
        (ordered.first.id, ordered.last.id),
        (ordered.last.id, ordered.first.id),
      ]) {
        final remoteRoutes = await remote.findRoutes(
          boardStopId: endpoints.$1,
          alightStopId: endpoints.$2,
        );
        final localRoutes = await local.findRoutes(
          boardStopId: endpoints.$1,
          alightStopId: endpoints.$2,
        );
        expect(remoteRoutes.map((r) => r.id), localRoutes.map((r) => r.id));
      }
      final id = 'anbessa_${corridor.id}';
      expect(
        (await remote.stopsOfRoute(id)).map((s) => s.id),
        (await local.stopsOfRoute(id)).map((s) => s.id),
      );
      expect(
        (await remote.stopsForJourney(
          routeId: id,
          boardStopId: ordered.first.id,
          alightStopId: ordered.last.id,
        )).map((s) => s.id),
        (await local.stopsForJourney(
          routeId: id,
          boardStopId: ordered.first.id,
          alightStopId: ordered.last.id,
        )).map((s) => s.id),
      );
    },
  );
}

import 'package:bus_route_helper/features/routes/data/database/app_database.dart';
import 'package:bus_route_helper/features/routes/data/drift_route_repository.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftRouteRepository repository;

  final checkedOn = DateTime.utc(2026, 12, 13);

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftRouteRepository(database);

    await database
        .into(database.stops)
        .insert(
          StopsCompanion.insert(
            id: 'mexico',
            name: 'Mexico',
            latitude: 9.0100,
            longitude: 38.7500,
            isPopular: const Value(true),
          ),
        );

    await database
        .into(database.stops)
        .insert(
          StopsCompanion.insert(
            id: 'megenagna',
            name: 'Megenagna',
            latitude: 9.0200,
            longitude: 38.8000,
            isPopular: const Value(true),
          ),
        );

    await database
        .into(database.stops)
        .insert(
          StopsCompanion.insert(
            id: 'bole',
            name: 'Bole',
            latitude: 8.9800,
            longitude: 38.7900,
          ),
        );

    await database
        .into(database.busRoutes)
        .insert(
          BusRoutesCompanion.insert(
            id: 'route_forward',
            name: 'Mexico - Megenagna - Bole',
            type: 'minibus',
          ),
        );

    await database
        .into(database.busRoutes)
        .insert(
          BusRoutesCompanion.insert(
            id: 'route_reverse',
            name: 'Bole - Megenagna - Mexico',
            type: 'anbessa',
          ),
        );

    await database.batch((batch) {
      batch.insertAll(database.routeStops, [
        RouteStopsCompanion.insert(
          routeId: 'route_forward',
          stopId: 'mexico',
          position: 0,
        ),
        RouteStopsCompanion.insert(
          routeId: 'route_forward',
          stopId: 'megenagna',
          position: 1,
        ),
        RouteStopsCompanion.insert(
          routeId: 'route_forward',
          stopId: 'bole',
          position: 2,
        ),
        RouteStopsCompanion.insert(
          routeId: 'route_reverse',
          stopId: 'bole',
          position: 0,
        ),
        RouteStopsCompanion.insert(
          routeId: 'route_reverse',
          stopId: 'megenagna',
          position: 1,
        ),
        RouteStopsCompanion.insert(
          routeId: 'route_reverse',
          stopId: 'mexico',
          position: 2,
        ),
      ]);
    });

    await database
        .into(database.fares)
        .insert(
          FaresCompanion.insert(
            routeId: 'route_forward',
            fromStopId: 'mexico',
            toStopId: 'megenagna',
            amountEtb: 25.0,
            checkedOn: checkedOn,
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  group('DriftRouteRepository', () {
    test('returns only popular stops', () async {
      final result = await repository.popularStops();

      expect(result.map((stop) => stop.id).toSet(), {'mexico', 'megenagna'});
      expect(result, hasLength(2));
    });

    test('searches stops by name without case sensitivity', () async {
      final result = await repository.searchStops('MEGENAGNA');

      expect(result, hasLength(1));
      expect(result.single.id, 'megenagna');
    });

    test('returns all stops for an empty search query', () async {
      final result = await repository.searchStops('  ');

      expect(result, hasLength(3));
    });

    test('finds a stop by ID and returns null when missing', () async {
      final found = await repository.stopById('mexico');
      final missing = await repository.stopById('unknown');

      expect(found?.name, 'Mexico');
      expect(missing, isNull);
    });

    test('finds a route and maps its transport type', () async {
      final found = await repository.routeById('route_reverse');
      final missing = await repository.routeById('unknown');

      expect(found?.type, TransportType.anbessa);
      expect(missing, isNull);
    });

    test('matches only routes with boarding before destination', () async {
      final forward = await repository.findRoutes(
        boardStopId: 'mexico',
        alightStopId: 'bole',
      );
      final reverse = await repository.findRoutes(
        boardStopId: 'bole',
        alightStopId: 'mexico',
      );

      expect(forward.map((route) => route.id).toSet(), {'route_forward'});
      expect(reverse.map((route) => route.id).toSet(), {'route_reverse'});
    });

    test('returns every valid route in the requested direction', () async {
      await database
          .into(database.busRoutes)
          .insert(
            BusRoutesCompanion.insert(
              id: 'another_forward',
              name: 'Mexico - Bole',
              type: 'anbessa',
            ),
          );
      await database.batch((batch) {
        batch.insertAll(database.routeStops, [
          RouteStopsCompanion.insert(
            routeId: 'another_forward',
            stopId: 'mexico',
            position: 10,
          ),
          RouteStopsCompanion.insert(
            routeId: 'another_forward',
            stopId: 'bole',
            position: 30,
          ),
        ]);
      });
      final routes = await repository.findRoutes(
        boardStopId: 'mexico',
        alightStopId: 'bole',
      );
      expect(routes.map((route) => route.id).toSet(), {
        'route_forward',
        'another_forward',
      });
    });

    test('rejects a reverse journey on a forward route', () async {
      final result = await repository.stopsForJourney(
        routeId: 'route_forward',
        boardStopId: 'bole',
        alightStopId: 'mexico',
      );

      expect(result, isEmpty);
    });

    test('returns only the selected journey segment', () async {
      final result = await repository.stopsForJourney(
        routeId: 'route_forward',
        boardStopId: 'mexico',
        alightStopId: 'bole',
      );

      expect(result.map((stop) => stop.id).toList(), [
        'mexico',
        'megenagna',
        'bole',
      ]);
    });

    test('returns empty journey stops for invalid endpoints', () async {
      final sameStop = await repository.stopsForJourney(
        routeId: 'route_forward',
        boardStopId: 'mexico',
        alightStopId: 'mexico',
      );
      final missingStop = await repository.stopsForJourney(
        routeId: 'route_forward',
        boardStopId: 'unknown',
        alightStopId: 'bole',
      );

      expect(sameStop, isEmpty);
      expect(missingStop, isEmpty);
      expect(
        await repository.findRoutes(
          boardStopId: 'mexico',
          alightStopId: 'unknown',
        ),
        isEmpty,
      );
    });

    test('does not assume a reverse fare exists', () async {
      final reverseFare = await repository.fareFor(
        routeId: 'route_forward',
        fromStopId: 'bole',
        toStopId: 'mexico',
      );

      expect(reverseFare, isNull);
    });
    test('returns route stops in their correct order', () async {
      final result = await repository.stopsOfRoute('route_forward');

      expect(result.map((stop) => stop.id).toList(), [
        'mexico',
        'megenagna',
        'bole',
      ]);
    });

    test('returns an empty list for an unknown route', () async {
      final result = await repository.stopsOfRoute('unknown');

      expect(result, isEmpty);
    });

    test('finds the fare for an exact route and stop pair', () async {
      final found = await repository.fareFor(
        routeId: 'route_forward',
        fromStopId: 'mexico',
        toStopId: 'megenagna',
      );

      final missing = await repository.fareFor(
        routeId: 'route_forward',
        fromStopId: 'mexico',
        toStopId: 'bole',
      );

      expect(found?.amountEtb, 25.0);
      expect(found?.checkedOn.toUtc(), checkedOn.toUtc());
      expect(missing, isNull);
    });
  });
}

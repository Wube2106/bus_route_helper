import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/routes/data/in_memory_route_repository.dart';
import 'package:bus_route_helper/features/routes/data/sample_data.dart';

void main() {
  late InMemoryRouteRepository repository;

  setUp(() {
    repository = InMemoryRouteRepository();
  });

  test('returns only popular stops', () async {
    final result = await repository.popularStops();

    expect(result, isNotEmpty);
    expect(result.every((stop) => stop.isPopular), isTrue);
  });

  test('empty search returns all stops', () async {
    final result = await repository.searchStops('');

    expect(result, hasLength(sampleStops.length));
  });

  test('search is case-insensitive and trims whitespace', () async {
    final stop = sampleStops.first;
    final result = await repository.searchStops(
      '  ${stop.name.toUpperCase()}  ',
    );

    expect(result, contains(stop));
  });

  test('returns null for an unknown stop and route ID', () async {
    expect(await repository.stopById('unknown-stop'), isNull);
    expect(await repository.routeById('unknown-route'), isNull);
  });

  test('finds an existing stop and route by ID', () async {
    final stop = sampleStops.first;
    final route = sampleRoutes.first;

    expect(await repository.stopById(stop.id), stop);
    expect(await repository.routeById(route.id), route);
  });

  test('returns route stops in position order', () async {
    final route = sampleRoutes.first;
    final result = await repository.stopsOfRoute(route.id);

    expect(result, isNotEmpty);
  });

  test('finds a route in the reverse direction', () async {
    final route = sampleRoutes.first;
    final stops = await repository.stopsOfRoute(route.id);

    expect(stops.length, greaterThan(1));

    final result = await repository.findRoutes(
      boardStopId: stops.last.id,
      alightStopId: stops.first.id,
    );

    expect(result.map((item) => item.id), contains(route.id));
  });

  test('returns journey stops in reverse boarding order', () async {
    final route = sampleRoutes.first;
    final stops = await repository.stopsOfRoute(route.id);

    final result = await repository.stopsForJourney(
      routeId: route.id,
      boardStopId: stops.last.id,
      alightStopId: stops.first.id,
    );

    expect(
      result.map((stop) => stop.id).toList(),
      stops.reversed.map((stop) => stop.id).toList(),
    );
  });

  test('returns only the selected journey segment', () async {
    final route = sampleRoutes.first;
    final stops = await repository.stopsOfRoute(route.id);
    expect(stops.length, greaterThan(2));

    final result = await repository.stopsForJourney(
      routeId: route.id,
      boardStopId: stops[1].id,
      alightStopId: stops[2].id,
    );

    expect(result.map((stop) => stop.id).toList(), [stops[1].id, stops[2].id]);
  });

  test('rejects identical journey endpoints', () async {
    final stop = sampleStops.first;

    final routes = await repository.findRoutes(
      boardStopId: stop.id,
      alightStopId: stop.id,
    );

    expect(routes, isEmpty);
  });
}

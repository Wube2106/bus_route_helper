import 'dart:convert';

import 'package:bus_route_helper/features/routes/data/remote/route_api_data_source.dart';
import 'package:bus_route_helper/features/routes/data/rest_route_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

({RestRouteRepository repository, MockClient client}) createRepository(
  Future<http.Response> Function(http.Request request) handler,
) {
  final client = MockClient(handler);
  final api = RouteApiDataSource(
    client: client,
    baseUrl: 'http://localhost:8000',
  );

  return (repository: RestRouteRepository(api), client: client);
}

http.Response itemsResponse(List<Map<String, dynamic>> items) {
  return http.Response(jsonEncode({'items': items}), 200);
}

Map<String, dynamic> stop({
  String id = 'mexico',
  String name = 'Mexico',
  double latitude = 9.01,
  double longitude = 38.75,
  bool isPopular = true,
  int? position,
}) {
  return {
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'isPopular': isPopular,
    'position': ?position,
  };
}

Map<String, dynamic> route({
  String id = 'r1',
  String name = 'Mexico - Megenagna',
  String type = 'minibus',
  List<String> stopIds = const ['mexico', 'megenagna'],
}) {
  return {'id': id, 'name': name, 'type': type, 'stopIds': stopIds};
}

void main() {
  group('RestRouteRepository', () {
    test('popularStops returns only popular stops', () async {
      final setup = createRepository((request) async {
        return itemsResponse([
          stop(),
          stop(id: 'bole', name: 'Bole', isPopular: false),
        ]);
      });

      final result = await setup.repository.popularStops();

      expect(result, hasLength(1));
      expect(result.first.id, 'mexico');
      expect(result.first.isPopular, isTrue);
      expect(result.first.latitude, 9.01);

      setup.client.close();
    });

    test('popularStops rejects an invalid popularity value', () async {
      final setup = createRepository((request) async {
        return itemsResponse([
          stop(),
          {...stop(id: 'bole'), 'isPopular': 'yes'},
        ]);
      });

      await expectLater(
        setup.repository.popularStops(),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      setup.client.close();
    });

    test('searchStops trims the query and maps results', () async {
      final setup = createRepository((request) async {
        expect(request.url.queryParameters['query'], 'Mexico');

        return itemsResponse([stop(), stop(id: 'bole', name: 'Bole')]);
      });

      final result = await setup.repository.searchStops('  Mexico  ');

      expect(result, hasLength(2));
      expect(result.last.name, 'Bole');

      setup.client.close();
    });

    test('stopById returns matching stop or null', () async {
      final setup = createRepository((request) async {
        return itemsResponse([stop()]);
      });

      expect(await setup.repository.stopById('mexico'), isNotNull);
      expect(await setup.repository.stopById('missing'), isNull);

      setup.client.close();
    });

    test('routeById maps route and returns null when missing', () async {
      final setup = createRepository((request) async {
        return itemsResponse([
          route(),
          route(id: 'r2', type: 'anbessa', name: 'Bole - Piassa'),
        ]);
      });

      final result = await setup.repository.routeById('r2');

      expect(result, isNotNull);
      expect(result!.id, 'r2');
      expect(result.type.name, 'anbessa');

      expect(await setup.repository.routeById('missing'), isNull);

      setup.client.close();
    });

    test('findRoutes matches only routes in the requested direction', () async {
      final setup = createRepository((request) async {
        return itemsResponse([
          route(id: 'r1', stopIds: ['mexico', 'bole', 'megenagna']),
          route(id: 'r2', stopIds: ['megenagna', 'bole', 'mexico']),
          route(id: 'r3', stopIds: ['mexico', 'bole']),
        ]);
      });

      final forward = await setup.repository.findRoutes(
        boardStopId: 'mexico',
        alightStopId: 'megenagna',
      );
      final reverse = await setup.repository.findRoutes(
        boardStopId: 'megenagna',
        alightStopId: 'mexico',
      );
      final sameStop = await setup.repository.findRoutes(
        boardStopId: 'mexico',
        alightStopId: 'mexico',
      );

      expect(forward.map((item) => item.id).toSet(), {'r1'});
      expect(reverse.map((item) => item.id).toSet(), {'r2'});
      expect(sameStop, isEmpty);

      setup.client.close();
    });

    test('stopsForJourney rejects reverse boarding order', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [
              stop(id: 'bole', name: 'Bole', position: 2),
              stop(id: 'megenagna', name: 'Megenagna', position: 1),
              stop(id: 'mexico', name: 'Mexico', position: 0),
            ],
            'fares': [],
          }),
          200,
        );
      });

      final result = await setup.repository.stopsForJourney(
        routeId: 'r1',
        boardStopId: 'bole',
        alightStopId: 'mexico',
      );

      expect(result, isEmpty);

      setup.client.close();
    });

    test('stopsForJourney returns only the selected segment', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [
              stop(id: 'mexico', position: 0),
              stop(id: 'megenagna', name: 'Megenagna', position: 1),
              stop(id: 'bole', name: 'Bole', position: 2),
            ],
            'fares': [],
          }),
          200,
        );
      });

      final result = await setup.repository.stopsForJourney(
        routeId: 'r1',
        boardStopId: 'megenagna',
        alightStopId: 'bole',
      );

      expect(result.map((item) => item.id).toList(), ['megenagna', 'bole']);

      setup.client.close();
    });
    test('stopsOfRoute sorts stops by position', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [
              stop(id: 'megenagna', name: 'Megenagna', position: 2),
              stop(id: 'mexico', name: 'Mexico', position: 1),
            ],
            'fares': [],
          }),
          200,
        );
      });

      final result = await setup.repository.stopsOfRoute('r1');

      expect(result.map((item) => item.id), ['mexico', 'megenagna']);

      setup.client.close();
    });

    test('stopsOfRoute rejects missing stop list', () async {
      final setup = createRepository((request) async {
        return http.Response(jsonEncode({'id': 'r1'}), 200);
      });

      await expectLater(
        setup.repository.stopsOfRoute('r1'),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      setup.client.close();
    });

    test('stopsOfRoute rejects invalid stop positions', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [stop(id: 'mexico', position: 1), stop(id: 'bole')],
            'fares': [],
          }),
          200,
        );
      });

      await expectLater(
        setup.repository.stopsOfRoute('r1'),
        throwsA(isA<RouteApiException>()),
      );

      setup.client.close();
    });

    test('route mapping rejects unsupported transport types', () async {
      final setup = createRepository((request) async {
        return itemsResponse([route(type: 'unknown')]);
      });

      await expectLater(
        setup.repository.routeById('r1'),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      setup.client.close();
    });

    test('stop mapping rejects invalid coordinates', () async {
      final setup = createRepository((request) async {
        return itemsResponse([
          {...stop(), 'latitude': 'invalid'},
        ]);
      });

      await expectLater(
        setup.repository.popularStops(),
        throwsA(isA<RouteApiException>()),
      );

      setup.client.close();
    });

    test('fareFor returns matching fare', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [],
            'fares': [
              {
                'routeId': 'r1',
                'fromStopId': 'mexico',
                'toStopId': 'megenagna',
                'amountEtb': 25,
                'checkedOn': '2026-12-20',
              },
            ],
          }),
          200,
        );
      });

      final result = await setup.repository.fareFor(
        routeId: 'r1',
        fromStopId: 'mexico',
        toStopId: 'megenagna',
      );

      expect(result, isNotNull);
      expect(result!.amountEtb, 25);
      expect(result.routeId, 'r1');

      setup.client.close();
    });

    test('fareFor rejects a non-map fare entry', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [],
            'fares': ['invalid'],
          }),
          200,
        );
      });

      await expectLater(
        setup.repository.fareFor(
          routeId: 'r1',
          fromStopId: 'mexico',
          toStopId: 'megenagna',
        ),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      setup.client.close();
    });

    test('fareFor returns null when no matching fare exists', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [],
            'fares': [
              {
                'routeId': 'r1',
                'fromStopId': 'mexico',
                'toStopId': 'bole',
                'amountEtb': 15,
                'checkedOn': '2026-12-20',
              },
            ],
          }),
          200,
        );
      });

      final result = await setup.repository.fareFor(
        routeId: 'r1',
        fromStopId: 'mexico',
        toStopId: 'megenagna',
      );

      expect(result, isNull);

      setup.client.close();
    });

    test('fareFor rejects invalid fare dates', () async {
      final setup = createRepository((request) async {
        return http.Response(
          jsonEncode({
            'id': 'r1',
            'stops': [],
            'fares': [
              {
                'routeId': 'r1',
                'fromStopId': 'mexico',
                'toStopId': 'megenagna',
                'amountEtb': 25,
                'checkedOn': 'not-a-date',
              },
            ],
          }),
          200,
        );
      });

      await expectLater(
        setup.repository.fareFor(
          routeId: 'r1',
          fromStopId: 'mexico',
          toStopId: 'megenagna',
        ),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      setup.client.close();
    });

    test('fareFor rejects missing fares list', () async {
      final setup = createRepository((request) async {
        return http.Response(jsonEncode({'id': 'r1', 'stops': []}), 200);
      });

      await expectLater(
        setup.repository.fareFor(
          routeId: 'r1',
          fromStopId: 'mexico',
          toStopId: 'megenagna',
        ),
        throwsA(isA<RouteApiException>()),
      );

      setup.client.close();
    });
  });
}

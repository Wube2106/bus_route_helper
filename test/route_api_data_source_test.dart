import 'dart:convert';

import 'package:bus_route_helper/features/routes/data/remote/route_api_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('RouteApiDataSource', () {
    test('getRoutes reads route items from the API', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/routes');
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'r1',
                'name': 'Mexico - Megenagna',
                'type': 'minibus',
                'stopIds': ['mexico', 'megenagna'],
              },
            ],
          }),
          200,
        );
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000/',
      );

      final routes = await source.getRoutes();

      expect(routes, hasLength(1));
      expect(routes.first['id'], 'r1');
      expect(routes.first['stopIds'], ['mexico', 'megenagna']);

      client.close();
    });

    test('getStops encodes and sends the search query', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/stops');
        expect(request.url.queryParameters['query'], 'Mexico & Bole');

        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'mexico',
                'name': 'Mexico',
                'latitude': 9.01,
                'longitude': 38.75,
                'isPopular': true,
              },
            ],
          }),
          200,
        );
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000',
      );

      final stops = await source.getStops(query: 'Mexico & Bole');

      expect(stops, hasLength(1));
      expect(stops.first['name'], 'Mexico');

      client.close();
    });

    test('getRoute reads route details', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/routes/r1');

        return http.Response(
          jsonEncode({
            'id': 'r1',
            'name': 'Mexico - Megenagna',
            'type': 'minibus',
            'stops': [],
            'fares': [],
          }),
          200,
        );
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000',
      );

      final route = await source.getRoute('r1');

      expect(route['id'], 'r1');
      expect(route['stops'], isEmpty);
      expect(route['fares'], isEmpty);

      client.close();
    });

    test('converts API error responses into RouteApiException', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'detail': {
              'code': 'route_not_found',
              'message': 'The requested route was not found.',
            },
          }),
          404,
        );
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000',
      );

      await expectLater(
        source.getRoute('missing'),
        throwsA(
          isA<RouteApiException>()
              .having((error) => error.statusCode, 'statusCode', 404)
              .having((error) => error.code, 'code', 'route_not_found'),
        ),
      );

      client.close();
    });

    test('rejects invalid JSON responses', () async {
      final client = MockClient((request) async {
        return http.Response('not valid JSON', 200);
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000',
      );

      await expectLater(
        source.getRoutes(),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_json',
          ),
        ),
      );

      client.close();
    });

    test('rejects responses without an items list', () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'unexpected': []}), 200);
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000',
      );

      await expectLater(
        source.getRoutes(),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      client.close();
    });

    test('rejects malformed entries inside the items list', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'items': ['not an object'],
          }),
          200,
        );
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000',
      );

      await expectLater(
        source.getRoutes(),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      client.close();
    });

    test(
      'classifies HTTP 503 as a server error, not a connection error',
      () async {
        final client = MockClient((request) async {
          return http.Response(
            jsonEncode({'detail': 'Service unavailable'}),
            503,
          );
        });

        final source = RouteApiDataSource(
          client: client,
          baseUrl: 'http://localhost:8000',
        );

        await expectLater(
          source.getRoutes(),
          throwsA(
            isA<RouteApiException>()
                .having((error) => error.statusCode, 'statusCode', 503)
                .having((error) => error.code, 'code', 'http_error'),
          ),
        );

        client.close();
      },
    );

    test('converts request timeouts into connection errors', () async {
      final client = MockClient((request) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return http.Response(jsonEncode({'items': []}), 200);
      });

      final source = RouteApiDataSource(
        client: client,
        baseUrl: 'http://localhost:8000',
        timeout: const Duration(milliseconds: 10),
      );

      await expectLater(
        source.getRoutes(),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'connection_error',
          ),
        ),
      );

      client.close();
    });
  });
}

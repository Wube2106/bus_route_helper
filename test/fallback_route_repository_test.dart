import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/routes/data/fallback_route_repository.dart';
import 'package:bus_route_helper/features/routes/data/remote/route_api_data_source.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/domain/route_repository.dart';

class FakeRouteRepository implements RouteRepository {
  FakeRouteRepository({this.error});

  final Object? error;
  int calls = 0;

  final Stop sampleStop = Stop(
    id: 'mexico',
    name: 'Mexico',
    latitude: 9.01,
    longitude: 38.75,
    isPopular: true,
  );

  final BusRoute sampleRoute = BusRoute(
    id: 'r1',
    name: 'Mexico - Megenagna',
    type: TransportType.minibus,
  );

  final Fare sampleFare = Fare(
    routeId: 'r1',
    fromStopId: 'mexico',
    toStopId: 'megenagna',
    amountEtb: 15,
    checkedOn: DateTime(2026, 12, 25),
  );

  Future<T> _result<T>(T value) async {
    calls++;
    if (error != null) throw error!;
    return value;
  }

  @override
  Future<List<Stop>> popularStops() => _result([sampleStop]);

  @override
  Future<List<Stop>> searchStops(String query) => _result([sampleStop]);

  @override
  Future<Stop?> stopById(String id) => _result(sampleStop);

  @override
  Future<BusRoute?> routeById(String id) => _result(sampleRoute);

  @override
  Future<List<BusRoute>> findRoutes({
    required String boardStopId,
    required String alightStopId,
  }) => _result([sampleRoute]);

  @override
  Future<List<Stop>> stopsOfRoute(String routeId) => _result([sampleStop]);
  @override
  Future<List<Stop>> stopsForJourney({
    required String routeId,
    required String boardStopId,
    required String alightStopId,
  }) => _result([sampleStop]);

  @override
  Future<List<RouteShapePoint>> shapePointsOfRoute(String routeId) async => [];
  @override
  Future<Fare?> fareFor({
    required String routeId,
    required String fromStopId,
    required String toStopId,
  }) => _result(sampleFare);
}

void main() {
  group('FallbackRouteRepository', () {
    test('delegates all repository methods to REST when it succeeds', () async {
      final remote = FakeRouteRepository();
      final local = FakeRouteRepository();
      final repository = FallbackRouteRepository(remote: remote, local: local);

      expect(await repository.popularStops(), [remote.sampleStop]);
      expect(await repository.searchStops('Mexico'), [remote.sampleStop]);
      expect(await repository.stopById('mexico'), remote.sampleStop);
      expect(await repository.routeById('r1'), remote.sampleRoute);
      expect(
        await repository.findRoutes(
          boardStopId: 'mexico',
          alightStopId: 'megenagna',
        ),
        [remote.sampleRoute],
      );
      expect(await repository.stopsOfRoute('r1'), [remote.sampleStop]);
      expect(
        await repository.stopsForJourney(
          routeId: 'r1',
          boardStopId: 'mexico',
          alightStopId: 'megenagna',
        ),
        [remote.sampleStop],
      );
      expect(
        await repository.fareFor(
          routeId: 'r1',
          fromStopId: 'mexico',
          toStopId: 'megenagna',
        ),
        remote.sampleFare,
      );

      expect(remote.calls, 8);
      expect(local.calls, 0);
    });

    test('uses local repository when REST has a connection error', () async {
      final remote = FakeRouteRepository(
        error: const RouteApiException(
          message: 'Server unavailable',
          code: 'connection_error',
        ),
      );
      final local = FakeRouteRepository();
      final repository = FallbackRouteRepository(remote: remote, local: local);

      expect(await repository.popularStops(), [local.sampleStop]);
      expect(remote.calls, 1);
      expect(local.calls, 1);
    });

    test('does not use local repository for other API errors', () async {
      final remote = FakeRouteRepository(
        error: const RouteApiException(
          message: 'Invalid server response',
          code: 'invalid_response',
        ),
      );
      final local = FakeRouteRepository();
      final repository = FallbackRouteRepository(remote: remote, local: local);

      await expectLater(
        repository.popularStops(),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.code,
            'code',
            'invalid_response',
          ),
        ),
      );

      expect(remote.calls, 1);
      expect(local.calls, 0);
    });

    test('does not use local repository for HTTP server errors', () async {
      final remote = FakeRouteRepository(
        error: const RouteApiException(
          message: 'Server error',
          statusCode: 503,
          code: 'http_error',
        ),
      );
      final local = FakeRouteRepository();
      final repository = FallbackRouteRepository(remote: remote, local: local);

      await expectLater(
        repository.popularStops(),
        throwsA(
          isA<RouteApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            503,
          ),
        ),
      );

      expect(remote.calls, 1);
      expect(local.calls, 0);
    });

    test('reports both errors when REST and local repository fail', () async {
      final remoteError = const RouteApiException(
        message: 'Server unavailable',
        code: 'connection_error',
      );
      final localError = Exception('Local database unavailable');

      final remote = FakeRouteRepository(error: remoteError);
      final local = FakeRouteRepository(error: localError);
      final repository = FallbackRouteRepository(remote: remote, local: local);

      await expectLater(
        repository.popularStops(),
        throwsA(
          isA<RouteRepositoryException>()
              .having(
                (error) => error.remoteError,
                'remoteError',
                same(remoteError),
              )
              .having(
                (error) => error.localError,
                'localError',
                same(localError),
              ),
        ),
      );

      expect(remote.calls, 1);
      expect(local.calls, 1);
    });
  });
}

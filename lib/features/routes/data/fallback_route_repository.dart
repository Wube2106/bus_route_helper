import '../domain/models.dart';
import '../domain/route_repository.dart';
import 'remote/route_api_data_source.dart';

/// Reports that both remote and local route data sources failed.
class RouteRepositoryException implements Exception {
  const RouteRepositoryException({
    required this.remoteError,
    required this.localError,
  });

  final Object remoteError;
  final Object localError;

  @override
  String toString() =>
      'Route data unavailable. API error: $remoteError. '
      'Local database error: $localError.';
}

/// Uses REST first and falls back to Drift only when the API is unreachable.
class FallbackRouteRepository implements RouteRepository {
  const FallbackRouteRepository({
    required this.remote,
    required this.local,
  });

  final RouteRepository remote;
  final RouteRepository local;

  Future<T> _withFallback<T>(
    Future<T> Function() remoteCall,
    Future<T> Function() localCall,
  ) async {
    try {
      return await remoteCall();
    } on RouteApiException catch (remoteError) {
      if (remoteError.code != 'connection_error') {
        rethrow;
      }

      try {
        return await localCall();
      } catch (localError) {
        throw RouteRepositoryException(
          remoteError: remoteError,
          localError: localError,
        );
      }
    }
  }

  @override
  Future<List<Stop>> popularStops() =>
      _withFallback(remote.popularStops, local.popularStops);

  @override
  Future<List<Stop>> searchStops(String query) =>
      _withFallback(
        () => remote.searchStops(query),
        () => local.searchStops(query),
      );

  @override
  Future<Stop?> stopById(String id) =>
      _withFallback(
        () => remote.stopById(id),
        () => local.stopById(id),
      );

  @override
  Future<BusRoute?> routeById(String id) =>
      _withFallback(
        () => remote.routeById(id),
        () => local.routeById(id),
      );

  @override
  Future<List<BusRoute>> findRoutes({
    required String boardStopId,
    required String alightStopId,
  }) =>
      _withFallback(
        () => remote.findRoutes(
          boardStopId: boardStopId,
          alightStopId: alightStopId,
        ),
        () => local.findRoutes(
          boardStopId: boardStopId,
          alightStopId: alightStopId,
        ),
      );

  @override
  Future<List<Stop>> stopsOfRoute(String routeId) =>
      _withFallback(
        () => remote.stopsOfRoute(routeId),
        () => local.stopsOfRoute(routeId),
      );

  @override
  Future<List<Stop>> stopsForJourney({
    required String routeId,
    required String boardStopId,
    required String alightStopId,
  }) =>
      _withFallback(
        () => remote.stopsForJourney(
          routeId: routeId,
          boardStopId: boardStopId,
          alightStopId: alightStopId,
        ),
        () => local.stopsForJourney(
          routeId: routeId,
          boardStopId: boardStopId,
          alightStopId: alightStopId,
        ),
      );
  @override
  Future<Fare?> fareFor({
    required String routeId,
    required String fromStopId,
    required String toStopId,
  }) =>
      _withFallback(
        () => remote.fareFor(
          routeId: routeId,
          fromStopId: fromStopId,
          toStopId: toStopId,
        ),
        () => local.fareFor(
          routeId: routeId,
          fromStopId: fromStopId,
          toStopId: toStopId,
        ),
      );
}

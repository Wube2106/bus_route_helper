import 'models.dart';

abstract interface class RouteRepository {
  Future<List<Stop>> popularStops();
  Future<List<Stop>> searchStops(String query);
  Future<Stop?> stopById(String id);
  Future<BusRoute?> routeById(String id);

  Future<List<BusRoute>> findRoutes({
    required String boardStopId,
    required String alightStopId,
  });

  Future<List<Stop>> stopsOfRoute(String routeId);

  /// Returns the inclusive stop sequence between two journey endpoints,
  /// ordered in the requested direction. Returns an empty list when the
  /// endpoints are missing, identical, or not on this route.
  Future<List<Stop>> stopsForJourney({
    required String routeId,
    required String boardStopId,
    required String alightStopId,
  });

  Future<Fare?> fareFor({
    required String routeId,
    required String fromStopId,
    required String toStopId,
  });
}

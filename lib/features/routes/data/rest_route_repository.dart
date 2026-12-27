import '../domain/models.dart' as domain;
import '../domain/route_repository.dart';
import 'remote/route_api_data_source.dart';

/// Implements the application repository using the FastAPI REST service.
class RestRouteRepository implements RouteRepository {
  RestRouteRepository(this._api);

  final RouteApiDataSource _api;

  domain.Stop _mapStop(Map<String, dynamic> json) {
    return domain.Stop(
      id: _string(json, 'id'),
      name: _string(json, 'name'),
      latitude: _double(json, 'latitude'),
      longitude: _double(json, 'longitude'),
      isPopular: _boolean(json, 'isPopular'),
    );
  }

  domain.BusRoute _mapRoute(Map<String, dynamic> json) {
    final type = _string(json, 'type');

    try {
      return domain.BusRoute(
        id: _string(json, 'id'),
        name: _string(json, 'name'),
        type: domain.TransportType.values.byName(type),
      );
    } on ArgumentError {
      throw RouteApiException(
        message: 'The server returned an unsupported transport type.',
        code: 'invalid_response',
      );
    }
  }

  domain.Fare _mapFare(Map<String, dynamic> json) {
    final checkedOnValue = _string(json, 'checkedOn');

    DateTime checkedOn;
    try {
      checkedOn = DateTime.parse(checkedOnValue);
    } on FormatException {
      throw const RouteApiException(
        message: 'The server returned an invalid fare date.',
        code: 'invalid_response',
      );
    }

    return domain.Fare(
      routeId: _string(json, 'routeId'),
      fromStopId: _string(json, 'fromStopId'),
      toStopId: _string(json, 'toStopId'),
      amountEtb: _double(json, 'amountEtb'),
      checkedOn: checkedOn,
    );
  }

  String _string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.isNotEmpty) return value;

    throw RouteApiException(
      message: 'The server returned an invalid "$key" field.',
      code: 'invalid_response',
    );
  }

  double _double(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num && value.isFinite) return value.toDouble();

    throw RouteApiException(
      message: 'The server returned an invalid "$key" field.',
      code: 'invalid_response',
    );
  }

  bool _boolean(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is bool) return value;

    throw RouteApiException(
      message: 'The server returned an invalid "$key" field.',
      code: 'invalid_response',
    );
  }

  List<String> _stopIds(Map<String, dynamic> route) {
    final value = route['stopIds'];
    if (value is List && value.every((item) => item is String)) {
      return value.cast<String>();
    }

    throw const RouteApiException(
      message: 'The server returned invalid route stop IDs.',
      code: 'invalid_response',
    );
  }

  Future<Map<String, dynamic>> _routeDetails(String routeId) {
    return _api.getRoute(routeId);
  }

  @override
  Future<List<domain.Stop>> popularStops() async {
    final stops = await _api.getStops();
    return stops
        .where((stop) => stop['isPopular'] == true)
        .map(_mapStop)
        .toList();
  }

  @override
  Future<List<domain.Stop>> searchStops(String query) async {
    final stops = await _api.getStops(query: query.trim());
    return stops.map(_mapStop).toList();
  }

  @override
  Future<domain.Stop?> stopById(String id) async {
    final stops = await _api.getStops();
    for (final stop in stops) {
      if (stop['id'] == id) return _mapStop(stop);
    }
    return null;
  }

  @override
  Future<domain.BusRoute?> routeById(String id) async {
    final routes = await _api.getRoutes();
    for (final route in routes) {
      if (route['id'] == id) return _mapRoute(route);
    }
    return null;
  }

  @override
  Future<List<domain.BusRoute>> findRoutes({
    required String boardStopId,
    required String alightStopId,
  }) async {
    final routes = await _api.getRoutes();
    final matchingRoutes = <domain.BusRoute>[];

    for (final route in routes) {
      final stopIds = _stopIds(route);
      final boardPosition = stopIds.indexOf(boardStopId);
      final alightPosition = stopIds.indexOf(alightStopId);

      if (boardPosition >= 0 &&
          alightPosition >= 0 &&
          boardPosition != alightPosition) {
        matchingRoutes.add(_mapRoute(route));
      }
    }

    return matchingRoutes;
  }

  @override
  Future<List<domain.Stop>> stopsOfRoute(String routeId) async {
    final details = await _routeDetails(routeId);
    final value = details['stops'];

    if (value is! List) {
      throw const RouteApiException(
        message: 'The server returned invalid route stops.',
        code: 'invalid_response',
      );
    }

    final stops = value.map((item) {
      if (item is! Map) {
        throw const RouteApiException(
          message: 'The server returned an invalid stop.',
          code: 'invalid_response',
        );
      }
      return Map<String, dynamic>.from(item);
    }).toList();

    stops.sort(
      (a, b) => _integer(a, 'position').compareTo(_integer(b, 'position')),
    );

    return stops.map(_mapStop).toList();
  }

  @override
  Future<List<domain.Stop>> stopsForJourney({
    required String routeId,
    required String boardStopId,
    required String alightStopId,
  }) async {
    if (boardStopId == alightStopId) return [];

    final stops = await stopsOfRoute(routeId);
    final boardIndex = stops.indexWhere((stop) => stop.id == boardStopId);
    final alightIndex = stops.indexWhere((stop) => stop.id == alightStopId);

    if (boardIndex < 0 || alightIndex < 0) return [];

    final start = boardIndex < alightIndex ? boardIndex : alightIndex;
    final end = boardIndex > alightIndex ? boardIndex : alightIndex;
    final segment = stops.sublist(start, end + 1);

    return boardIndex < alightIndex ? segment : segment.reversed.toList();
  }

  int _integer(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;

    throw RouteApiException(
      message: 'The server returned an invalid "$key" field.',
      code: 'invalid_response',
    );
  }

  @override
  Future<domain.Fare?> fareFor({
    required String routeId,
    required String fromStopId,
    required String toStopId,
  }) async {
    final details = await _routeDetails(routeId);
    final value = details['fares'];

    if (value is! List) {
      throw const RouteApiException(
        message: 'The server returned invalid route fares.',
        code: 'invalid_response',
      );
    }

    for (final item in value) {
      if (item is! Map) continue;
      final fare = Map<String, dynamic>.from(item);

      if (fare['routeId'] == routeId &&
          fare['fromStopId'] == fromStopId &&
          fare['toStopId'] == toStopId) {
        return _mapFare(fare);
      }
    }

    return null;
  }
}

import '../domain/models.dart';
import '../domain/route_repository.dart';

// These pairs share a corridor and are 6.7 m and 2.8 m apart respectively.
// IDs outside this reviewed list remain independent, even with the same name.
const passengerStationGroups = <String, List<String>>{
  'node/7080440208': ['node/7080440208', 'node/10932115667'],
  'node/7080440203': ['node/7080440203', 'node/10929412719'],
};

String passengerStationId(String stopId) {
  for (final group in passengerStationGroups.entries) {
    if (group.value.contains(stopId)) return group.key;
  }
  return stopId;
}

List<String> passengerStationStops(String stopId) =>
    passengerStationGroups[passengerStationId(stopId)] ?? [stopId];

const _stationLabels = <String, String>{
  'node/11412861796': 'Mexico · SH072',
  'node/10902267327': 'Mexico · Tx Kolfa 008',
  'node/10926094675': 'Megenagna · Tx YK 010',
  'node/7080440204': 'Lem Hotel · A24',
  'node/10932115661': 'Lem Hotel · Tx KRK 002',
  'node/7105584908': 'Arat Kilo · C17 stop 3',
  'node/7041071480': 'Arat Kilo · C17 stop 4',
};

String passengerStationLabel(Stop stop) =>
    _stationLabels[passengerStationId(stop.id)] ?? stop.name.trim();

// Bole refers to the specific Bole Bridge stop shown to the passenger.
const popularPassengerStops = <String, String>{
  'node/10911725505': 'Ayertena',
  'node/7080440203': 'Megenagna',
  'node/11412861795': 'Bole',
  'node/10925096459': 'Shiromeda',
};

typedef RouteJourneyStops = ({String fromId, String toId});

/// Resolves a passenger selection to the actual ordered stops of one route.
RouteJourneyStops? resolvePassengerJourney(
  List<String> orderedStops, {
  required String fromId,
  required String toId,
}) {
  if (passengerStationId(fromId) == passengerStationId(toId)) return null;
  final from = passengerStationStops(fromId);
  final to = passengerStationStops(toId);
  String? boarding;
  for (final stop in orderedStops) {
    if (boarding == null && from.contains(stop)) {
      boarding = stop;
    } else if (boarding != null && to.contains(stop)) {
      return (fromId: boarding, toId: stop);
    }
  }
  return null;
}

Future<List<BusRoute>> findPassengerRoutes(
  RouteRepository repository, {
  required String fromId,
  required String toId,
}) async {
  if (passengerStationId(fromId) == passengerStationId(toId)) return [];
  final routes = <String, BusRoute>{};
  for (final from in passengerStationStops(fromId)) {
    for (final to in passengerStationStops(toId)) {
      for (final route in await repository.findRoutes(
        boardStopId: from,
        alightStopId: to,
      )) {
        routes[route.id] = route;
      }
    }
  }
  return routes.values.toList()..sort((a, b) {
    final type = a.type.name.compareTo(b.type.name);
    return type != 0 ? type : a.id.compareTo(b.id);
  });
}

Future<RouteJourneyStops?> resolveRouteJourney(
  RouteRepository repository, {
  required String routeId,
  required String fromId,
  required String toId,
}) async {
  final stops = await repository.stopsOfRoute(routeId);
  return resolvePassengerJourney(
    stops.map((stop) => stop.id).toList(),
    fromId: fromId,
    toId: toId,
  );
}

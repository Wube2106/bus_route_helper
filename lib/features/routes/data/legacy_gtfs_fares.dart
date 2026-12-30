import '../domain/models.dart';
import 'gtfs_dataset.dart';
import 'sample_data.dart';

/// Transfers a legacy fare only for identical stop IDs and transport type.
/// Ambiguous legacy fares are left unknown.
Fare? matchLegacyFare({
  required String routeId,
  required TransportType type,
  required String fromStopId,
  required String toStopId,
}) {
  final routeTypes = {for (final route in sampleRoutes) route.id: route.type};
  final matches = sampleFares
      .where(
        (fare) =>
            routeTypes[fare.routeId] == type &&
            fare.fromStopId == fromStopId &&
            fare.toStopId == toStopId,
      )
      .toList();
  if (matches.length != 1) return null;
  final fare = matches.single;
  return Fare(
    routeId: routeId,
    fromStopId: fromStopId,
    toStopId: toStopId,
    amountEtb: fare.amountEtb,
    checkedOn: fare.checkedOn,
  );
}

/// Finds verified full-route fares for the imported GTFS route IDs.
List<Fare> verifiedGtfsFares(GtfsDataset dataset) {
  final fares = <Fare>[];
  for (final corridor in dataset.routes) {
    if (corridor.stops.length < 2) continue;
    final stops = corridor.stops.toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    for (final type in TransportType.values) {
      final fare = matchLegacyFare(
        routeId: '${type.name}_${corridor.id}',
        type: type,
        fromStopId: stops.first.id,
        toStopId: stops.last.id,
      );
      if (fare != null) fares.add(fare);
    }
  }
  return fares;
}

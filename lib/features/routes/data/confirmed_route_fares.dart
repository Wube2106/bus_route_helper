import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models.dart';
import 'gtfs_dataset.dart';

/// User-confirmed fares for exact ordered stop pairs.
Future<List<Fare>> loadConfirmedRouteFares(GtfsDataset dataset) async {
  final text = await rootBundle.loadString(
    'assets/data/confirmed_route_fares.json',
  );
  final rows = jsonDecode(text) as List<dynamic>;
  final routeStops = <String, List<String>>{};
  for (final corridor in dataset.routes) {
    final stops = corridor.stops.toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    if (stops.length < 2) {
      throw FormatException('Route ${corridor.id} has no endpoints.');
    }
    for (final type in TransportType.values) {
      routeStops['${type.name}_${corridor.id}'] = stops
          .map((s) => s.id)
          .toList();
    }
  }
  final fares = <Fare>[];
  final seen = <String>{};
  for (final raw in rows) {
    final row = raw as Map<String, dynamic>;
    final id = row['routeId'] as String;
    final from = row['fromStopId'] as String;
    final to = row['toStopId'] as String;
    final amount = (row['amountEtb'] as num).toDouble();
    final stops = routeStops[id];
    final start = stops?.indexOf(from) ?? -1;
    final end = stops?.indexOf(to) ?? -1;
    if (!seen.add(id) ||
        start < 0 ||
        end <= start ||
        !amount.isFinite ||
        amount <= 0) {
      throw FormatException('Invalid confirmed fare for $id.');
    }
    fares.add(
      Fare(
        routeId: id,
        fromStopId: from,
        toStopId: to,
        amountEtb: amount,
        checkedOn: DateTime.parse(row['checkedOn'] as String),
      ),
    );
  }
  if (seen.length != routeStops.length) {
    throw const FormatException('Missing confirmed route fares.');
  }
  return fares;
}

import 'dart:convert';

import 'package:flutter/services.dart';

class GtfsDataset {
  GtfsDataset(this.routes);

  final List<GtfsRouteData> routes;

  static Future<GtfsDataset> load() async {
    final jsonText = await rootBundle.loadString(
      'assets/data/addismap_selected_routes.json',
    );

    final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
    final routes = (decoded['routes'] as List<dynamic>)
        .map((item) => GtfsRouteData.fromJson(item as Map<String, dynamic>))
        .toList();

    if (routes.length != 8) {
      throw FormatException(
        'Expected 8 selected GTFS corridors; found ${routes.length}.',
      );
    }

    return GtfsDataset(routes);
  }
}

class GtfsRouteData {
  GtfsRouteData({
    required this.id,
    required this.name,
    required this.journey,
    required this.stops,
    required this.shapePoints,
  });

  final String id;
  final String name;
  final String journey;
  final List<GtfsStopData> stops;
  final List<GtfsShapeData> shapePoints;

  factory GtfsRouteData.fromJson(Map<String, dynamic> json) {
    return GtfsRouteData(
      id: json['id'] as String,
      name: json['route_short_name'] as String,
      journey: json['journey'] as String,
      stops: (json['stops'] as List<dynamic>)
          .map((item) => GtfsStopData.fromJson(item as Map<String, dynamic>))
          .toList(),
      shapePoints: (json['shape_points'] as List<dynamic>)
          .map((item) => GtfsShapeData.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GtfsStopData {
  GtfsStopData({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.sequence,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int sequence;

  factory GtfsStopData.fromJson(Map<String, dynamic> json) {
    return GtfsStopData(
      id: json['stop_id'] as String,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      sequence: json['stop_sequence'] as int,
    );
  }
}

class GtfsShapeData {
  GtfsShapeData({
    required this.latitude,
    required this.longitude,
    required this.sequence,
  });

  final double latitude;
  final double longitude;
  final int sequence;

  factory GtfsShapeData.fromJson(Map<String, dynamic> json) {
    return GtfsShapeData(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      sequence: json['sequence'] as int,
    );
  }
}

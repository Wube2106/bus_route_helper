import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:bus_route_helper/features/routes/domain/models.dart';

import 'route_map_geometry.dart';

/// Geographic visualization using GTFS geometry when available.
class RouteGeographicMap extends StatelessWidget {
  const RouteGeographicMap({
    required this.stops,
    this.shapePoints = const [],
    this.onStopTap,
    this.currentLocation,
    this.boardStopId,
    this.alightStopId,
    this.showBaseMap = true,
    this.tileUrlTemplate = const String.fromEnvironment(
      'MAP_TILE_URL',
      defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    ),
    super.key,
  });

  final List<Stop> stops;
  final List<RouteShapePoint> shapePoints;
  final ValueChanged<Stop>? onStopTap;
  final LatLng? currentLocation;
  final String? boardStopId;
  final String? alightStopId;
  final bool showBaseMap;
  final String? tileUrlTemplate;

  static const String _userAgentPackageName = 'com.example.bus_route_helper';

  @override
  Widget build(BuildContext context) {
    if (stops.isEmpty) {
      return const Center(child: Text('No route stops to display.'));
    }

    final stopPoints = stops
        .map((stop) => LatLng(stop.latitude, stop.longitude))
        .toList(growable: false);

    final geometry = routeMapGeometry(
      stops: stops,
      shapePoints: shapePoints,
      boardStopId: boardStopId,
      alightStopId: alightStopId,
    );
    final routePoints = geometry.points;
    final compactMarkers = MediaQuery.sizeOf(context).width < 480;

    final bounds = LatLngBounds.fromPoints(
      routeMapCameraPoints(stops, routePoints, currentLocation),
    );

    final map = FlutterMap(
      key: ValueKey((currentLocation, Object.hashAll(routePoints))),
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(
          bounds: bounds,
          // Leave room for the route even in a short browser viewport.
          padding: const EdgeInsets.all(16),
        ),
        minZoom: 3,
        maxZoom: 19,
      ),
      children: [
        if (showBaseMap && tileUrlTemplate != null)
          TileLayer(
            urlTemplate: tileUrlTemplate,
            userAgentPackageName: _userAgentPackageName,
            maxNativeZoom: 19,
          ),
        if (routePoints.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: routePoints,
                strokeWidth: 5,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (currentLocation != null)
              Marker(
                point: currentLocation!,
                width: 44,
                height: 44,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                  size: 34,
                ),
              ),
            for (var index = 0; index < stops.length; index++)
              Marker(
                point: stopPoints[index],
                width: compactMarkers ? 30 : 148,
                height: compactMarkers ? 30 : 48,
                child: Semantics(
                  button: onStopTap != null,
                  label: 'Stop ${index + 1}: ${stops[index].name}',
                  child: GestureDetector(
                    onTap: onStopTap == null
                        ? null
                        : () => onStopTap!(stops[index]),
                    child: compactMarkers
                        ? Tooltip(
                            message: stops[index].name,
                            child: CircleAvatar(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary,
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      stops[index].name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ),
          ],
        ),
        if (showBaseMap && tileUrlTemplate != null)
          ExpandableAttributionLayer(
            expandedBuilder: (context) => const Padding(
              padding: EdgeInsets.all(8),
              child: Text('© OpenStreetMap contributors'),
            ),
          ),
      ],
    );
    return Column(
      children: [
        if (geometry.incomplete)
          Semantics(
            liveRegion: true,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Verified route geometry is unavailable or incomplete for this journey.',
              ),
            ),
          ),
        Expanded(child: map),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RouteGeographicMapProbe extends StatelessWidget {
  const RouteGeographicMapProbe({super.key});

  @override
  Widget build(BuildContext context) {
    final points = [const LatLng(9.03, 38.74), const LatLng(9.04, 38.75)];

    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.all(100),
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.bus_route_helper',
          maxNativeZoom: 19,
        ),
        PolylineLayer(
          polylines: [
            Polyline(
              points: points,
              strokeWidth: 5,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
        const ExpandableAttributionLayer(expandedBuilder: _attribution),
      ],
    );
  }

  static Widget _attribution(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(8),
      child: Text('© OpenStreetMap contributors'),
    );
  }
}

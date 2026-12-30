import 'package:bus_route_helper/features/map/presentation/route_geographic_map.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final stops = [
    Stop(
      id: 's1',
      name: 'Mexico Station',
      latitude: 9.00417,
      longitude: 38.753251,
    ),
    Stop(id: 's2', name: 'Legehar', latitude: 9.01165, longitude: 38.75310),
    Stop(id: 's3', name: 'Piassa', latitude: 9.0337, longitude: 38.7548),
  ];

  Widget buildMap({
    required List<Stop> stops,
    List<RouteShapePoint> shapePoints = const [],
    ValueChanged<Stop>? onStopTap,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          height: 600,
          child: RouteGeographicMap(
            stops: stops,
            shapePoints: shapePoints,
            onStopTap: onStopTap,
            showBaseMap: false,
          ),
        ),
      ),
    );
  }

  testWidgets('displays every route stop marker', (tester) async {
    await tester.pumpWidget(buildMap(stops: stops));
    await tester.pumpAndSettle();

    expect(find.text('Mexico Station'), findsOneWidget);
    expect(find.text('Legehar'), findsOneWidget);
    expect(find.text('Piassa'), findsOneWidget);
    expect(find.byType(MarkerLayer), findsOneWidget);
  });

  testWidgets('draws supplied geometry instead of connecting stops', (
    tester,
  ) async {
    final shape = [
      for (var i = 0; i < stops.length; i++)
        RouteShapePoint(
          routeId: 'r',
          position: i,
          latitude: stops[i].latitude + (i == 1 ? 0.001 : 0),
          longitude: stops[i].longitude,
        ),
    ];
    await tester.pumpWidget(buildMap(stops: stops, shapePoints: shape));
    await tester.pumpAndSettle();

    final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));

    expect(layer.polylines, hasLength(1));
    expect(layer.polylines.first.points, hasLength(3));
    expect(layer.polylines.first.points.first.latitude, stops.first.latitude);
    expect(layer.polylines.first.points.last.latitude, stops.last.latitude);
    expect(layer.polylines.first.points[1].latitude, shape[1].latitude);
  });

  testWidgets('missing geometry shows a notice without a straight line', (
    tester,
  ) async {
    await tester.pumpWidget(buildMap(stops: stops));
    await tester.pumpAndSettle();
    expect(find.byType(PolylineLayer), findsNothing);
    expect(find.textContaining('geometry is unavailable'), findsOneWidget);
    expect(find.byType(MarkerLayer), findsOneWidget);
  });

  testWidgets('tapping a marker returns its corresponding stop', (
    tester,
  ) async {
    Stop? selected;

    await tester.pumpWidget(
      buildMap(stops: stops, onStopTap: (stop) => selected = stop),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Legehar'));
    expect(selected?.id, 's2');
    expect(selected?.name, 'Legehar');
  });

  testWidgets('handles an empty stop list', (tester) async {
    await tester.pumpWidget(buildMap(stops: const []));
    expect(find.text('No route stops to display.'), findsOneWidget);
  });
}

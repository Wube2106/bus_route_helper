import 'package:bus_route_helper/features/map/presentation/route_map_geometry.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_dataset.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all supplied shapes follow stop direction and flag incomplete starts',
    () async {
      final dataset = await GtfsDataset.load();
      for (final corridor in dataset.routes) {
        final stops = [
          for (final s
              in (corridor.stops.toList()
                ..sort((a, b) => a.sequence.compareTo(b.sequence))))
            Stop(
              id: s.id,
              name: s.name,
              latitude: s.latitude,
              longitude: s.longitude,
            ),
        ];
        for (final type in ['anbessa', 'minibus']) {
          final points = [
            for (var i = 0; i < corridor.shapePoints.length; i++)
              RouteShapePoint(
                routeId: '${type}_${corridor.id}',
                position: i,
                latitude: corridor.shapePoints[i].latitude,
                longitude: corridor.shapePoints[i].longitude,
              ),
          ];
          final geometry = routeMapGeometry(stops: stops, shapePoints: points);
          expect(
            geometry.points,
            hasLength(points.length),
            reason: corridor.id,
          );
          expect(geometry.points.first.latitude, points.first.latitude);
          expect(
            geometry.incomplete,
            ['gtfs_10534848', 'gtfs_15902171'].contains(corridor.id),
            reason: corridor.id,
          );
          final partial = routeMapGeometry(
            stops: stops,
            shapePoints: points,
            boardStopId: stops[1].id,
            alightStopId: stops.last.id,
          );
          expect(
            partial.points.length,
            greaterThanOrEqualTo(2),
            reason: corridor.id,
          );
          expect(partial.incomplete, isFalse);
          if (corridor.id == 'gtfs_15902171' ||
              corridor.id == 'gtfs_10534848') {
            final missing = routeMapGeometry(
              stops: stops,
              shapePoints: points,
              boardStopId: stops.first.id,
              alightStopId: stops[1].id,
            );
            expect(missing.points, isEmpty);
            expect(missing.incomplete, isTrue);
          }
        }
      }
    },
  );

  test('camera bounds include location and missing shapes have no line', () {
    const stops = [
      Stop(id: 'a', name: 'A', latitude: 9, longitude: 38),
      Stop(id: 'b', name: 'B', latitude: 9.1, longitude: 38),
    ];
    const location = LatLng(9.5, 38.5);
    final geometry = routeMapGeometry(stops: stops, shapePoints: []);
    expect(geometry.points, isEmpty);
    expect(geometry.incomplete, isTrue);
    expect(
      routeMapCameraPoints(stops, geometry.points, location),
      contains(location),
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/routes/data/gtfs_dataset.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads all eight selected GTFS corridors and their geometry', () async {
    final dataset = await GtfsDataset.load();

    expect(dataset.routes, hasLength(8));

    for (final route in dataset.routes) {
      expect(route.id, startsWith('gtfs_'));
      expect(route.name, isNotEmpty);
      expect(route.journey, isNotEmpty);
      expect(route.stops, isNotEmpty);
      expect(route.shapePoints, isNotEmpty);

      for (final stop in route.stops) {
        expect(stop.latitude, inInclusiveRange(-90, 90));
        expect(stop.longitude, inInclusiveRange(-180, 180));
      }

      for (final point in route.shapePoints) {
        expect(point.latitude, inInclusiveRange(-90, 90));
        expect(point.longitude, inInclusiveRange(-180, 180));
      }
    }

    final routeIds = dataset.routes
        .expand((route) => ['anbessa_${route.id}', 'minibus_${route.id}'])
        .toSet();

    expect(routeIds, hasLength(16));
  });
}

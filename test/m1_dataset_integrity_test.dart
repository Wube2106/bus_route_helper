import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/routes/data/sample_data.dart';

void main() {
  group('M1 transport dataset integrity', () {
    test('contains the expected number of records', () {
      expect(sampleStops.length, 18);
      expect(sampleRoutes.length, 12);
      expect(sampleRouteStops.length, 50);
      expect(sampleFares.length, 12);
    });

    test('contains no duplicate stop or route IDs', () {
      final stopIds = sampleStops.map((stop) => stop.id).toList();
      final routeIds = sampleRoutes.map((route) => route.id).toList();

      expect(stopIds.toSet().length, stopIds.length);
      expect(routeIds.toSet().length, routeIds.length);
    });

    test('all stop coordinates are within valid geographic ranges', () {
      for (final stop in sampleStops) {
        expect(
          stop.latitude,
          inInclusiveRange(-90, 90),
          reason: 'Invalid latitude for ${stop.name}',
        );
        expect(
          stop.longitude,
          inInclusiveRange(-180, 180),
          reason: 'Invalid longitude for ${stop.name}',
        );
      }
    });

    test('every route-stop relationship references existing records', () {
      final stopIds = sampleStops.map((stop) => stop.id).toSet();
      final routeIds = sampleRoutes.map((route) => route.id).toSet();

      for (final routeStop in sampleRouteStops) {
        expect(routeIds, contains(routeStop.routeId));
        expect(stopIds, contains(routeStop.stopId));
      }
    });

    test('every route has unique consecutive stop positions', () {
      for (final route in sampleRoutes) {
        final routeStops = sampleRouteStops
            .where((item) => item.routeId == route.id)
            .toList();

        expect(routeStops, isNotEmpty, reason: '${route.id} has no stops');

        final positions = routeStops.map((item) => item.position).toList()
          ..sort();

        expect(
          positions,
          List<int>.generate(positions.length, (index) => index),
          reason: '${route.id} has invalid or duplicate positions',
        );

        final stopIds = routeStops.map((item) => item.stopId).toSet();
        expect(
          stopIds.length,
          routeStops.length,
          reason: '${route.id} contains a duplicate stop',
        );
      }
    });

    test('every fare references valid stops on its route', () {
      final routeIds = sampleRoutes.map((route) => route.id).toSet();

      for (final fare in sampleFares) {
        expect(routeIds, contains(fare.routeId));

        final routeStops = sampleRouteStops
            .where((item) => item.routeId == fare.routeId)
            .toList();

        final stopIds = routeStops.map((item) => item.stopId).toSet();

        expect(stopIds, contains(fare.fromStopId));
        expect(stopIds, contains(fare.toStopId));

        expect(fare.amountEtb, greaterThan(0));

        final fromPosition = routeStops
            .firstWhere((item) => item.stopId == fare.fromStopId)
            .position;

        final toPosition = routeStops
            .firstWhere((item) => item.stopId == fare.toStopId)
            .position;

        expect(
          fromPosition,
          lessThan(toPosition),
          reason: 'Fare direction is incorrect for ${fare.routeId}',
        );
      }
    });

    test('contains no duplicate fare records for the same journey', () {
      final fareKeys = sampleFares
          .map((fare) => '${fare.routeId}|${fare.fromStopId}|${fare.toStopId}')
          .toList();

      expect(fareKeys.toSet().length, fareKeys.length);
    });
  });
}

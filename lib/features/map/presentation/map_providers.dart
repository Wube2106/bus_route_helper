import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bus_route_helper/core/location/location_providers.dart';

import '../../routes/domain/models.dart';
import '../../routes/presentation/providers.dart';

final mapRouteProvider = FutureProvider.family<BusRoute?, String>(
  (ref, routeId) => ref.watch(routeRepositoryProvider).routeById(routeId),
);

final mapStopsProvider = FutureProvider.family<List<Stop>, String>(
  (ref, routeId) => ref.watch(routeRepositoryProvider).stopsOfRoute(routeId),
);

final mapShapePointsProvider =
    FutureProvider.family<List<RouteShapePoint>, String>(
      (ref, routeId) =>
          ref.watch(routeRepositoryProvider).shapePointsOfRoute(routeId),
    );

final allMapStopsProvider = FutureProvider<List<Stop>>(
  (ref) => ref.watch(routeRepositoryProvider).searchStops(''),
);

final nearestStopProvider =
    FutureProvider<({Stop stop, double distanceMeters})?>((ref) async {
      final position = await ref.watch(currentLocationProvider.future);
      if (position == null) return null;

      final stops = await ref.watch(allMapStopsProvider.future);
      if (stops.isEmpty) return null;

      Stop? nearest;
      var shortestDistance = double.infinity;

      for (final stop in stops) {
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          stop.latitude,
          stop.longitude,
        );

        if (distance < shortestDistance) {
          shortestDistance = distance;
          nearest = stop;
        }
      }

      return nearest == null
          ? null
          : (stop: nearest, distanceMeters: shortestDistance);
    });

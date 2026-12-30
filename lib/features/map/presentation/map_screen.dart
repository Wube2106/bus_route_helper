import 'dart:math' as math;

import 'package:bus_route_helper/core/location/location_providers.dart';
import 'package:bus_route_helper/features/map/presentation/route_geographic_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../routes/domain/models.dart';
import '../../search/presentation/search_providers.dart';
import 'map_providers.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, this.routeId, this.showBaseMap = true});

  final String? routeId;
  final bool showBaseMap;

  @override
  Widget build(BuildContext context) {
    final id = routeId;
    return Scaffold(
      appBar: AppBar(title: const Text('Map View')),
      body: id == null
          ? const _EmptyMap()
          : _RouteMap(routeId: id, showBaseMap: showBaseMap),
    );
  }
}

class _EmptyMap extends StatelessWidget {
  const _EmptyMap();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose a route to see it on the map.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Search routes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteMap extends ConsumerWidget {
  const _RouteMap({required this.routeId, required this.showBaseMap});

  final String routeId;
  final bool showBaseMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final resolved = ref.watch(resolvedRouteJourneyProvider(routeId)).value;
    final stops = ref.watch(mapStopsProvider(routeId));
    final shapePoints = ref.watch(mapShapePointsProvider(routeId));
    final route = ref.watch(mapRouteProvider(routeId));
    final fare = ref.watch(routeFareProvider(routeId));
    final currentLocation = ref.watch(currentLocationProvider);
    final access = ref.watch(locationResultProvider).value?.status;
    final nearestStop = ref.watch(nearestStopProvider);

    return stops.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          const Center(child: Text('Could not load the route.')),
      data: (stopList) {
        if (stopList.isEmpty) {
          return const Center(child: Text('This route has no stops yet.'));
        }
        final routeValue = route.value;
        final typeLabel = routeValue?.type == TransportType.anbessa
            ? 'Anbessa'
            : 'Minibus';
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: math.max(220.0, constraints.maxHeight - 100),
                  child: Container(
                    width: double.infinity,
                    color: colors.surfaceContainerHighest,
                    child: Semantics(
                      container: true,
                      label:
                          'Route map. Stops in order: ${stopList.map((stop) => stop.name).join(', ')}',
                      child: RouteGeographicMap(
                        stops: stopList,
                        shapePoints: shapePoints.value ?? const [],
                        boardStopId: resolved?.fromId,
                        alightStopId: resolved?.toId,
                        currentLocation: currentLocation.value == null
                            ? null
                            : LatLng(
                                currentLocation.value!.latitude,
                                currentLocation.value!.longitude,
                              ),
                        showBaseMap: showBaseMap,
                        onStopTap: (stop) {
                          ref
                              .read(journeyQueryProvider.notifier)
                              .setFrom(stop.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${stop.name} selected as starting point',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                currentLocation.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'Checking location. You can still tap a stop to choose your starting point.',
                    ),
                  ),
                  error: (error, stack) => const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'Location unavailable. Tap a stop on the map to choose your starting point.',
                    ),
                  ),
                  data: (position) => position == null
                      ? Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(switch (access) {
                            LocationAccess.servicesOff => 'Location services are off. Enable GPS or tap a stop to choose your starting point.',
                            LocationAccess.denied => 'Location permission was denied. Tap a stop to choose your starting point.',
                            LocationAccess.deniedForever => 'Location permission is permanently denied. Enable it in system settings or tap a stop.',
                            _ => 'Location unavailable. Tap a stop on the map to choose your starting point.',
                          }),
                        )
                      : const SizedBox.shrink(),
                ),
                nearestStop.when(
                  loading: () => const SizedBox.shrink(),
                  error: (error, stack) => const SizedBox.shrink(),
                  data: (result) => result == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Nearest stop: ${result.stop.name} · ${result.distanceMeters.toStringAsFixed(0)} m',
                          ),
                        ),
                ),
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          routeValue?.name ?? 'Route',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$typeLabel · ${stopList.length} stops'
                          '${fare.value == null ? '' : ' · ETB ${fare.value!.amountEtb}'}',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

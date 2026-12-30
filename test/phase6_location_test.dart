import 'package:bus_route_helper/core/location/location_providers.dart';
import 'package:bus_route_helper/core/location/location_service.dart';
import 'package:bus_route_helper/features/map/presentation/map_providers.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class _Location implements LocationService {
  _Location(this.permission, {this.requested, this.failure});
  final LocationPermission permission;
  final LocationPermission? requested;
  final Object? failure;
  var requests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => true;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    if (failure != null) throw failure!;
    return requested ?? permission;
  }

  @override
  Future<Position> getCurrentPosition() async => Position(
    latitude: 9,
    longitude: 38.75,
    timestamp: DateTime.utc(2026),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  test(
    'granted permission finds the nearest stop using the device position',
    () async {
      final location = _Location(
        LocationPermission.denied,
        requested: LocationPermission.whileInUse,
      );
      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(location),
          allMapStopsProvider.overrideWith(
            (ref) async => const [
              Stop(id: 'far', name: 'Far', latitude: 9.2, longitude: 38.75),
              Stop(id: 'near', name: 'Near', latitude: 9.001, longitude: 38.75),
            ],
          ),
        ],
      );
      addTearDown(container.dispose);
      final result = await container.read(locationResultProvider.future);
      expect(result.status, LocationAccess.available);
      expect(result.position?.latitude, 9);
      final nearest = await container.read(nearestStopProvider.future);
      expect(nearest?.stop.id, 'near');
      expect(nearest!.distanceMeters, inExclusiveRange(100, 120));
      expect(location.requests, 1);
    },
  );

  test('undetermined web permission does not request a position', () async {
    final location = _Location(LocationPermission.unableToDetermine);
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(location)],
    );
    addTearDown(container.dispose);
    expect(
      (await container.read(locationResultProvider.future)).status,
      LocationAccess.unavailable,
    );
    expect(location.requests, 0);
  });

  test(
    'permission request failure propagates to the recoverable error state',
    () async {
      final location = _Location(
        LocationPermission.denied,
        failure: StateError('unavailable'),
      );
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(location)],
      );
      addTearDown(container.dispose);
      await expectLater(
        container.read(locationResultProvider.future),
        throwsStateError,
      );
    },
  );
}

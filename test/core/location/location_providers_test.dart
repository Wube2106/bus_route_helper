import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bus_route_helper/core/location/location_providers.dart';
import 'package:bus_route_helper/core/location/location_service.dart';

class FakeLocationService implements LocationService {
  bool enabled = true;
  LocationPermission permission = LocationPermission.denied;
  LocationPermission requestedPermission = LocationPermission.denied;
  int requestCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requestCount++;
    return requestedPermission;
  }

  @override
  Future<Position> getCurrentPosition() async {
    throw UnimplementedError(
      'Position should not be requested in these tests.',
    );
  }
}

class HangingLocationService extends FakeLocationService {
  @override
  Future<Position> getCurrentPosition() => Completer<Position>().future;
}

void main() {
  testWidgets('reports unavailable location when the GPS request times out', (
    tester,
  ) async {
    final service = HangingLocationService()
      ..permission = LocationPermission.always;
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);
    expect(container.read(currentLocationProvider).isLoading, isTrue);
    await tester.pump();
    await tester.pump(const Duration(seconds: 21));
    expect(container.read(currentLocationProvider).hasError, isTrue);
    expect(
      container.read(currentLocationProvider).error,
      isA<TimeoutException>(),
    );
  });

  test('returns null when location services are disabled', () async {
    final service = FakeLocationService()..enabled = false;
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    expect(await container.read(currentLocationProvider.future), isNull);
    expect(service.requestCount, 0);
    expect(
      (await container.read(locationResultProvider.future)).status,
      LocationAccess.servicesOff,
    );
  });

  test('returns null when permission is denied', () async {
    final service = FakeLocationService();
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    expect(await container.read(currentLocationProvider.future), isNull);
    expect(service.requestCount, 1);
    expect(
      (await container.read(locationResultProvider.future)).status,
      LocationAccess.denied,
    );
  });

  test('returns null when permission is permanently denied', () async {
    final service = FakeLocationService()
      ..permission = LocationPermission.deniedForever;
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    expect(await container.read(currentLocationProvider.future), isNull);
    expect(service.requestCount, 0);
    expect(
      (await container.read(locationResultProvider.future)).status,
      LocationAccess.deniedForever,
    );
  });
}

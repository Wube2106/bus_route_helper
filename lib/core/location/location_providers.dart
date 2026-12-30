import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);

enum LocationAccess {
  available,
  servicesOff,
  denied,
  deniedForever,
  unavailable,
}

typedef LocationResult = ({Position? position, LocationAccess status});

final locationResultProvider = FutureProvider<LocationResult>((ref) async {
  final service = ref.watch(locationServiceProvider);
  return _loadCurrentLocation(service).timeout(const Duration(seconds: 20));
}, retry: (retryCount, error) => null);

final currentLocationProvider = FutureProvider<Position?>((ref) async {
  return (await ref.watch(locationResultProvider.future)).position;
}, retry: (retryCount, error) => null);

Future<LocationResult> _loadCurrentLocation(LocationService service) async {
  if (!await service.isLocationServiceEnabled()) {
    return (position: null, status: LocationAccess.servicesOff);
  }
  var permission = await service.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await service.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    return (position: null, status: LocationAccess.deniedForever);
  }
  if (permission == LocationPermission.denied) {
    return (position: null, status: LocationAccess.denied);
  }
  if (permission != LocationPermission.always &&
      permission != LocationPermission.whileInUse) {
    return (position: null, status: LocationAccess.unavailable);
  }
  return (
    position: await service.getCurrentPosition(),
    status: LocationAccess.available,
  );
}

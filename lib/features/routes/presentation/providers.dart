import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart'
    hide Stop, BusRoute, Fare, RouteStop;
import '../data/drift_route_repository.dart';
import '../domain/models.dart';
import '../domain/route_repository.dart';
import '../../preferences/presentation/preferences_providers.dart';

/// Provides the persistent SQLite database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
});

/// Provides the Drift implementation of the route repository.
final driftRouteRepositoryProvider = Provider<RouteRepository>((ref) {
  return DriftRouteRepository(ref.watch(appDatabaseProvider));
});

/// Current application repository, backed by persistent SQLite storage.
final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => ref.watch(driftRouteRepositoryProvider),
);

/// Popular destinations for the Home screen.
final popularStopsProvider = FutureProvider<List<Stop>>(
  (ref) => ref.watch(routeRepositoryProvider).popularStops(),
);

/// The type filter on Route Results: null means "All".
class TypeFilterNotifier extends Notifier<TransportType?> {
  @override
  TransportType? build() {
    return ref.watch(preferencesBootstrapProvider).transportFilter;
  }

  void select(TransportType? type) {
    state = type;

    // A null filter means All, so the repository removes the stored value.
    unawaited(
      ref.read(preferencesRepositoryProvider).writeTransportFilter(type),
    );
  }
}

final typeFilterProvider = NotifierProvider<TypeFilterNotifier, TransportType?>(
  TypeFilterNotifier.new,
);

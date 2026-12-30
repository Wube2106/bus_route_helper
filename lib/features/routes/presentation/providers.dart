import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../data/database/app_database.dart'
    hide Stop, BusRoute, Fare, RouteStop;
import '../data/drift_route_repository.dart';
import '../data/passenger_stations.dart';
import '../data/remote/route_api_data_source.dart';
import '../data/rest_route_repository.dart';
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

/// Provides the HTTP client used by the REST API.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Provides the REST API data source.
final routeApiDataSourceProvider = Provider<RouteApiDataSource>((ref) {
  return RouteApiDataSource(
    client: ref.watch(httpClientProvider),
    baseUrl: ApiConfig.baseUrl,
  );
});

/// Provides the remote REST repository.
final restRouteRepositoryProvider = Provider<RouteRepository>((ref) {
  return RestRouteRepository(ref.watch(routeApiDataSourceProvider));
});

/// Provides the local Drift repository.
final driftRouteRepositoryProvider = Provider<RouteRepository>((ref) {
  return DriftRouteRepository(ref.watch(appDatabaseProvider));
});

/// Uses the validated, bundled GTFS dataset for all active journey data.
final routeRepositoryProvider = Provider<RouteRepository>((ref) {
  return ref.watch(driftRouteRepositoryProvider);
});

/// Popular destinations for the Home screen.
final popularStopsProvider = FutureProvider<List<Stop>>((ref) async {
  final repository = ref.watch(routeRepositoryProvider);
  final stops = await Future.wait(
    popularPassengerStops.keys.map(repository.stopById),
  );
  return stops.whereType<Stop>().toList();
});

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

import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/map/presentation/map_screen.dart';
import 'package:bus_route_helper/features/map/presentation/route_geographic_map.dart';
import 'package:bus_route_helper/core/location/location_providers.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';

import 'helpers/seeded_database.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('narrow map retains space when location is unavailable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(319, 429);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = (await tester.runAsync(createSeededTestDatabase))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
          locationResultProvider.overrideWith(
            (ref) async => (position: null, status: LocationAccess.servicesOff),
          ),
          routeRepositoryProvider.overrideWith(
            (ref) => ref.watch(driftRouteRepositoryProvider),
          ),
        ],
        child: const MaterialApp(
          home: MapScreen(routeId: 'anbessa_gtfs_10534848', showBaseMap: false),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester.getSize(find.byType(RouteGeographicMap)).height,
      greaterThanOrEqualTo(220),
    );
    expect(find.textContaining('Location services are off'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(database.close);
  });

  testWidgets('map without a route shows the empty state', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: MapScreen())),
    );

    expect(find.text('Choose a route to see it on the map.'), findsOneWidget);
  });

  testWidgets('map with a route shows the summary card', (tester) async {
    final database = (await tester.runAsync(createSeededTestDatabase))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
          locationResultProvider.overrideWith(
            (ref) async => (position: null, status: LocationAccess.servicesOff),
          ),
          routeRepositoryProvider.overrideWith(
            (ref) => ref.watch(driftRouteRepositoryProvider),
          ),
        ],
        child: const MaterialApp(
          home: MapScreen(routeId: 'anbessa_gtfs_10466290', showBaseMap: false),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('stops'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => database.close());
  });

  testWidgets('map screen supports 200 percent text scaling', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final database = (await tester.runAsync(createSeededTestDatabase))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
          locationResultProvider.overrideWith(
            (ref) async => (position: null, status: LocationAccess.servicesOff),
          ),
          routeRepositoryProvider.overrideWith(
            (ref) => ref.watch(driftRouteRepositoryProvider),
          ),
        ],
        child: const MaterialApp(
          home: MapScreen(routeId: 'anbessa_gtfs_10466290', showBaseMap: false),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('stops'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => database.close());
  });
}

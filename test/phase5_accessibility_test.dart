import 'package:bus_route_helper/core/location/location_providers.dart';
import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/auth/presentation/sign_in_screen.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_screen.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_view_providers.dart';
import 'package:bus_route_helper/features/map/presentation/map_screen.dart';
import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/data/in_memory_route_repository.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/routes/presentation/route_details_screen.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_screen.dart';
import 'package:bus_route_helper/features/search/presentation/home_screen.dart';
import 'package:bus_route_helper/features/search/presentation/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut extends AuthNotifier {
  @override
  AppUser? build() => null;
}

void main() {
  for (final width in [360.0, 900.0]) {
    testWidgets('primary screens fit at ${width.toInt()} pixels', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedPreferencesRepository(
        await SharedPreferences.getInstance(),
      );
      for (final screen in const [
        HomeScreen(),
        ResultsScreen(),
        CompareScreen(),
        SignInScreen(),
        SavedScreen(),
        RouteDetailsScreen(routeId: 'r1'),
        MapScreen(routeId: 'r1', showBaseMap: false),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authStateProvider.overrideWith(_SignedOut.new),
              routeRepositoryProvider.overrideWithValue(
                InMemoryRouteRepository(),
              ),
              preferencesRepositoryProvider.overrideWithValue(prefs),
              preferencesBootstrapProvider.overrideWithValue(
                const PreferencesBootstrap(
                  lastSearch: null,
                  transportFilter: null,
                ),
              ),
              locationResultProvider.overrideWith(
                (ref) async => (position: null, status: LocationAccess.denied),
              ),
              compareEntriesProvider.overrideWith(
                (ref) async => const [
                  (
                    route: BusRoute(
                      id: 'r1',
                      name: 'Route 1',
                      type: TransportType.anbessa,
                    ),
                    stopCount: 3,
                    fare: null,
                  ),
                  (
                    route: BusRoute(
                      id: 'r2',
                      name: 'Route 2',
                      type: TransportType.minibus,
                    ),
                    stopCount: 4,
                    fare: null,
                  ),
                ],
              ),
              compareJourneyNamesProvider.overrideWith(
                (ref) async => (from: 'Mexico', to: 'Bole'),
              ),
            ],
            child: MaterialApp(home: screen),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: screen.runtimeType.toString(),
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}

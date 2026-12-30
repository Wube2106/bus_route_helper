import 'dart:async';

import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/route_details_screen.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class TestJourneyQueryNotifier extends JourneyQueryNotifier {
  @override
  JourneyQuery build() => (fromId: 'mexico', toId: 'bole');
}

const testRoute = BusRoute(
  id: 'r1',
  name: 'Mexico - Bole',
  type: TransportType.minibus,
);

const testStops = [
  Stop(id: 'mexico', name: 'Mexico', latitude: 9.01, longitude: 38.75),
  Stop(id: 'bole', name: 'Bole', latitude: 8.99, longitude: 38.79),
];

Widget buildScreen({
  required Future<BusRoute?> Function(String) routeLoader,
  required Future<List<Stop>> Function(String) stopsLoader,
  Future<Fare?> Function(String)? fareLoader,
  GoRouter? router,
}) {
  return ProviderScope(
    overrides: [
      routeByIdProvider.overrideWith((ref, id) => routeLoader(id)),
      stopsOfRouteProvider.overrideWith((ref, id) => stopsLoader(id)),
      routeFareProvider.overrideWith(
        (ref, id) => fareLoader?.call(id) ?? Future.value(null),
      ),
      journeyQueryProvider.overrideWith(TestJourneyQueryNotifier.new),
      resolvedRouteJourneyProvider.overrideWith(
        (ref, id) async => (fromId: 'mexico', toId: 'bole'),
      ),
    ],
    child: router == null
        ? const MaterialApp(home: RouteDetailsScreen(routeId: 'r1'))
        : MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('RouteDetailsScreen', () {
    testWidgets('shows loading indicator while route loads', (tester) async {
      final completer = Completer<BusRoute?>();

      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) => completer.future,
          stopsLoader: (_) async => testStops,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Route Details'), findsOneWidget);

      completer.complete(testRoute);
      await tester.pumpAndSettle();
    });

    testWidgets('shows error when route cannot load', (tester) async {
      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) => Future.error(Exception('Network error')),
          stopsLoader: (_) async => testStops,
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Could not load route details. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows message when route does not exist', (tester) async {
      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) async => null,
          stopsLoader: (_) async => testStops,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Route not found.'), findsOneWidget);
    });

    testWidgets('shows error when route stops cannot load', (tester) async {
      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) async => testRoute,
          stopsLoader: (_) => Future.error(Exception('Stops error')),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Could not load route stops. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows message when route has no stops', (tester) async {
      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) async => testRoute,
          stopsLoader: (_) async => [],
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('No stops are available for this route.'),
        findsOneWidget,
      );
    });

    testWidgets('displays route, stops, fare and journey labels', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) async => testRoute,
          stopsLoader: (_) async => testStops,
          fareLoader: (_) async => Fare(
            routeId: 'r1',
            fromStopId: 'mexico',
            toStopId: 'bole',
            amountEtb: 25,
            checkedOn: DateTime(2026, 12, 25),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Mexico - Bole'), findsOneWidget);
      expect(find.textContaining('ETB 25'), findsOneWidget);
      expect(find.text('Minibus'), findsOneWidget);
      expect(find.text('Stops along this route'), findsOneWidget);
      expect(find.text('Mexico'), findsOneWidget);
      expect(find.text('Bole'), findsOneWidget);
      expect(find.text('Board here'), findsOneWidget);
      expect(find.text('Get off here'), findsOneWidget);
      expect(find.text('Save route'), findsOneWidget);
      expect(find.text('View on map'), findsOneWidget);
    });

    testWidgets('supports 200 percent text scaling', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) async => testRoute,
          stopsLoader: (_) async => testStops,
          fareLoader: (_) async => Fare(
            routeId: 'r1',
            fromStopId: 'mexico',
            toStopId: 'bole',
            amountEtb: 25,
            checkedOn: DateTime(2026, 12, 25),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Stops along this route'), findsOneWidget);
      expect(find.text('Mexico - Bole'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('View on map opens the selected route in the map', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/route/r1',
        routes: [
          GoRoute(
            path: '/route/:id',
            builder: (context, state) =>
                RouteDetailsScreen(routeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/map',
            builder: (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Map View')),
              body: Text(
                'Selected route: ${state.uri.queryParameters['route']}',
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        buildScreen(
          routeLoader: (_) async => testRoute,
          stopsLoader: (_) async => testStops,
          router: router,
        ),
      );
      await tester.pumpAndSettle();

      final mapButton = find.widgetWithText(FilledButton, 'View on map');
      expect(mapButton, findsOneWidget);
      await tester.tap(mapButton);
      await tester.pumpAndSettle();

      expect(find.text('Map View'), findsOneWidget);
      expect(find.text('Selected route: r1'), findsOneWidget);
    });
  });
}

import 'package:bus_route_helper/features/auth/presentation/sign_in_screen.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_screen.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_view_providers.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/search/presentation/results_screen.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _routeOne = BusRoute(
  id: 'r1',
  name: 'Mexico - Bole',
  type: TransportType.minibus,
);

const _routeTwo = BusRoute(
  id: 'r2',
  name: 'Mexico - Piazza',
  type: TransportType.anbessa,
);

const _mexico = Stop(
  id: 'mexico',
  name: 'Mexico',
  latitude: 9.01,
  longitude: 38.75,
);

const _bole = Stop(id: 'bole', name: 'Bole', latitude: 8.99, longitude: 38.79);

Widget _scaledScreen(Widget screen) {
  return ProviderScope(
    child: MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: screen,
      ),
    ),
  );
}

class _TestTypeFilterNotifier extends TypeFilterNotifier {
  @override
  TransportType? build() => null;
}

class _TestJourneyQueryNotifier extends JourneyQueryNotifier {
  @override
  JourneyQuery build() => (fromId: 'mexico', toId: 'bole');
}

void main() {
  testWidgets('Sign In supports 200 percent text scaling', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_scaledScreen(const SignInScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Compare Routes supports 200 percent text scaling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          compareEntriesProvider.overrideWith(
            (ref) async => [
              (
                route: _routeOne,
                stopCount: 5,
                fare: Fare(
                  routeId: 'r1',
                  fromStopId: 'mexico',
                  toStopId: 'bole',
                  amountEtb: 25,
                  checkedOn: DateTime(2026, 12, 25),
                ),
              ),
              (
                route: _routeTwo,
                stopCount: 7,
                fare: Fare(
                  routeId: 'r2',
                  fromStopId: 'mexico',
                  toStopId: 'bole',
                  amountEtb: 30,
                  checkedOn: DateTime(2026, 12, 25),
                ),
              ),
            ],
          ),
          compareJourneyNamesProvider.overrideWith(
            (ref) async => (from: 'Mexico', to: 'Bole'),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: const CompareScreen(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Compare Routes'), findsOneWidget);
    expect(find.textContaining('Mexico'), findsWidgets);
    expect(find.text('Mexico - Bole'), findsOneWidget);
    expect(find.text('Mexico - Piazza'), findsOneWidget);
    expect(find.text('Get route suggestion'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Compare Routes stacks cards on narrow screens', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          compareEntriesProvider.overrideWith(
            (ref) async => [
              (
                route: _routeOne,
                stopCount: 5,
                fare: Fare(
                  routeId: 'r1',
                  fromStopId: 'mexico',
                  toStopId: 'bole',
                  amountEtb: 25,
                  checkedOn: DateTime(2026, 12, 25),
                ),
              ),
              (
                route: _routeTwo,
                stopCount: 7,
                fare: Fare(
                  routeId: 'r2',
                  fromStopId: 'mexico',
                  toStopId: 'bole',
                  amountEtb: 30,
                  checkedOn: DateTime(2026, 12, 25),
                ),
              ),
            ],
          ),
          compareJourneyNamesProvider.overrideWith(
            (ref) async => (from: 'Mexico', to: 'Bole'),
          ),
        ],
        child: const MaterialApp(home: CompareScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final first = tester.getTopLeft(find.text('Mexico - Bole'));
    final second = tester.getTopLeft(find.text('Mexico - Piazza'));

    expect(second.dy, greaterThan(first.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Compare Routes places cards side by side on wide screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          compareEntriesProvider.overrideWith(
            (ref) async => [
              (
                route: _routeOne,
                stopCount: 5,
                fare: Fare(
                  routeId: 'r1',
                  fromStopId: 'mexico',
                  toStopId: 'bole',
                  amountEtb: 25,
                  checkedOn: DateTime(2026, 12, 25),
                ),
              ),
              (
                route: _routeTwo,
                stopCount: 7,
                fare: Fare(
                  routeId: 'r2',
                  fromStopId: 'mexico',
                  toStopId: 'bole',
                  amountEtb: 30,
                  checkedOn: DateTime(2026, 12, 25),
                ),
              ),
            ],
          ),
          compareJourneyNamesProvider.overrideWith(
            (ref) async => (from: 'Mexico', to: 'Bole'),
          ),
        ],
        child: const MaterialApp(home: CompareScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final first = tester.getTopLeft(find.text('Mexico - Bole'));
    final second = tester.getTopLeft(find.text('Mexico - Piazza'));

    expect(second.dx, greaterThan(first.dx));
    expect(second.dy, closeTo(first.dy, 1));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Search Results supports 200 percent text scaling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          typeFilterProvider.overrideWith(_TestTypeFilterNotifier.new),
          journeyQueryProvider.overrideWith(_TestJourneyQueryNotifier.new),
          journeyResultsProvider.overrideWith(
            (ref) async => [_routeOne, _routeTwo],
          ),
          stopByIdProvider.overrideWith(
            (ref, id) async => id == 'mexico' ? _mexico : _bole,
          ),
          routeFareProvider.overrideWith((ref, id) async => null),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: const ResultsScreen(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Mexico - Bole'), findsOneWidget);
    expect(find.text('Mexico - Piazza'), findsOneWidget);
    expect(find.text('Compare routes (0/2)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

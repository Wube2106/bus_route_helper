import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/map/presentation/map_screen.dart';
import 'helpers/seeded_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('map without a route shows the empty state', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: MapScreen())),
    );

    expect(find.text('Choose a route to see it on the map.'), findsOneWidget);
  });

  testWidgets('map with a route shows the summary card', (tester) async {
    final database = await createSeededTestDatabase();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          routeRepositoryProvider.overrideWith((ref) => ref.watch(driftRouteRepositoryProvider)),
        ],
        child: const MaterialApp(home: MapScreen(routeId: 'r1')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('stops'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });

  testWidgets('map screen supports 200 percent text scaling', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final database = await createSeededTestDatabase();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          routeRepositoryProvider.overrideWith(
            (ref) => ref.watch(driftRouteRepositoryProvider),
          ),
        ],
        child: const MaterialApp(home: MapScreen(routeId: 'r1')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('stops'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });
}

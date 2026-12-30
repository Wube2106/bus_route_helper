import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/saved/domain/saved_route.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_screen.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_view_providers.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_providers.dart';

class _TestAuthNotifier extends AuthNotifier {
  @override
  AppUser? build() =>
      const AppUser(uid: 'test-user', email: 'test@example.com');
}

class _OfflineSavedRoutes extends SavedRoutesNotifier {
  @override
  Future<List<SavedRoute>> build() async => [];

  @override
  Future<void> remove(SavedRoute route) async => throw Exception('offline');
}

void main() {
  testWidgets('reports a failed saved-route removal', (tester) async {
    final saved = SavedRoute(
      routeId: 'anbessa_gtfs_10466290',
      boardStopId: 'node/7080440208',
      alightStopId: 'node/7080440203',
      createdAt: DateTime(2026, 12, 30),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(_TestAuthNotifier.new),
          savedRoutesProvider.overrideWith(_OfflineSavedRoutes.new),
          savedEntriesProvider.overrideWith(
            (ref) async => [
              (
                saved: saved,
                routeName: 'A24',
                typeLabel: 'Anbessa',
                fromName: 'Mexico',
                toName: 'Megenagna',
                fare: null,
                isAvailable: true,
              ),
            ],
          ),
        ],
        child: const MaterialApp(home: SavedScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not remove this route. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('Saved Routes remains usable at 200% text scaling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(_TestAuthNotifier.new),
          savedEntriesProvider.overrideWith(
            (ref) async => [
              (
                saved: SavedRoute(
                  routeId: 'r1',
                  boardStopId: 's1',
                  alightStopId: 's2',
                  createdAt: DateTime(2026, 12, 25),
                ),
                routeName: 'Test Route',
                typeLabel: 'Anbessa',
                fromName: 'Mexico',
                toName: 'Bole',
                fare: null,
                isAvailable: true,
              ),
            ],
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: const SavedScreen(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Saved Routes'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('Test Route'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

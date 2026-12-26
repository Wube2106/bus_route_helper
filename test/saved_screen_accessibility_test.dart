import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/saved/domain/saved_route.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_screen.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_view_providers.dart';

class _TestAuthNotifier extends AuthNotifier {
  @override
  AppUser? build() => const AppUser(
        uid: 'test-user',
        email: 'test@example.com',
      );
}

void main() {
  testWidgets('Saved Routes remains usable at 200% text scaling',
      (tester) async {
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
              ),
            ],
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(2.0),
            ),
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

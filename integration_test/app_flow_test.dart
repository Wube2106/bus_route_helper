import 'package:bus_route_helper/core/config/app_environment.dart';
import 'package:bus_route_helper/features/map/presentation/map_screen.dart';
import 'package:bus_route_helper/features/map/presentation/route_geographic_map.dart';
import 'package:bus_route_helper/features/routes/presentation/route_details_screen.dart';
import 'package:bus_route_helper/main.dart' as app;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 150 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  expect(finder, findsWidgets);
}

Future<void> _scrollTo(WidgetTester tester, Finder finder, double delta) async {
  await tester.scrollUntilVisible(
    finder,
    delta,
    scrollable: find.byType(Scrollable).last,
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('development journey, comparison and account lifecycle', (
    tester,
  ) async {
    expect(AppEnvironment.current.isDevelopment, isTrue);
    await app.main();
    await _waitFor(tester, find.text('Where are you going today?'));
    await _waitFor(tester, find.byType(DropdownMenu<String>));
    if (FirebaseAuth.instance.currentUser != null) {
      await FirebaseAuth.instance.signOut();
    }
    await tester.tap(find.byType(DropdownMenu<String>).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mexico').last);
    await tester.tap(find.text('Mexico').last);
    await tester.pumpAndSettle();
    final destination = find.widgetWithText(ListTile, 'Megenagna');
    await _scrollTo(tester, destination, 300);
    await tester.tap(destination);
    await _waitFor(tester, find.textContaining('A24'));
    await _waitFor(tester, find.textContaining('Tx KRK 002'));
    await _waitFor(tester, find.textContaining('ETB 20'));
    await _waitFor(tester, find.textContaining('ETB 15'));
    for (final name in ['A24', 'Tx KRK 002']) {
      final tile = find
          .ancestor(
            of: find.textContaining(name),
            matching: find.byType(ListTile),
          )
          .first;
      final checkbox = find.descendant(
        of: tile,
        matching: find.byType(Checkbox),
      );
      await _scrollTo(tester, checkbox, 250);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Compare routes (2/2)'));
    await _waitFor(tester, find.textContaining('Fare: ETB 20'));
    await _waitFor(tester, find.textContaining('Fare: ETB 15'));
    await _scrollTo(tester, find.text('Hosted AI options'), 300);
    await tester.tap(find.text('Hosted AI options'));
    await tester.pumpAndSettle();
    expect(find.text('Hosted AI suggestions'), findsOneWidget);
    await tester.tap(find.text('Use local only'));
    await _waitFor(tester, find.text('Local route suggestion'));
    await tester.ensureVisible(find.text('View details').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View details').first);
    await _waitFor(tester, find.text('Stops along this route'));
    await tester.tap(find.text('Save route'));
    await _waitFor(tester, find.text('Sign in to save this journey.'));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    final email =
        'phase6-${DateTime.now().microsecondsSinceEpoch}@example.test';
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'test-password-123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await _waitFor(tester, find.text('Route saved.'));
    final detailsScreen = tester.widget<RouteDetailsScreen>(
      find.byType(RouteDetailsScreen),
    );
    final selectedRouteId = detailsScreen.routeId;
    final mapButton = find.widgetWithText(FilledButton, 'View on map');
    expect(mapButton, findsOneWidget);
    await tester.ensureVisible(mapButton);
    await tester.tap(mapButton);
    await tester.pump();
    await _waitFor(tester, find.byType(MapScreen));
    expect(
      tester.widget<MapScreen>(find.byType(MapScreen)).routeId,
      selectedRouteId,
    );
    await _waitFor(tester, find.text('Map View'));
    final routeMap = find.byType(RouteGeographicMap);
    await _waitFor(tester, routeMap);
    expect(tester.widget<RouteGeographicMap>(routeMap).stops, isNotEmpty);
    await tester.tap(find.text('Saved').last);
    await _waitFor(tester, find.byTooltip('Remove'));
    await _waitFor(tester, find.textContaining('ETB 20'));
    await FirebaseAuth.instance.signOut();
    await _waitFor(tester, find.text('Sign in to see and save your routes.'));
    await tester.tap(find.text('Sign in'));
    await _waitFor(tester, find.widgetWithText(TextFormField, 'Email'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'test-password-123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await _waitFor(tester, find.byTooltip('Remove'));
    expect(find.textContaining('ETB 20'), findsWidgets);
    await tester.tap(find.byTooltip('Remove'));
    await _waitFor(tester, find.textContaining('No saved routes yet'));
    await FirebaseAuth.instance.currentUser?.delete();
  }, timeout: const Timeout(Duration(minutes: 5)));
}

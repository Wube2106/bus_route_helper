import 'package:bus_route_helper/core/router.dart';
import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/compare/data/hosted_suggestion_service.dart';
import 'package:bus_route_helper/features/compare/presentation/suggestion_providers.dart';
import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_providers.dart';
import 'package:bus_route_helper/main.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/seeded_database.dart';

class _SignedIn extends AuthNotifier {
  @override
  AppUser build() => const AppUser(uid: 'qa-user', email: 'qa@example.test');
}

Future<void> _select(WidgetTester tester, int index, String name) async {
  await tester.tap(find.byType(DropdownMenu<String>).at(index));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(name).last);
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsWidgets);
}

void main() {
  testWidgets('search, compare, reject hosted AI, save and remove a journey', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = SharedPreferencesRepository(
      await SharedPreferences.getInstance(),
    );
    final database = (await tester.runAsync(createSeededTestDatabase))!;
    final firestore = FakeFirebaseFirestore();
    var hostedRequests = 0;
    final client = MockClient((request) async {
      hostedRequests++;
      return http.Response('{"detail":"unavailable"}', 503);
    });
    addTearDown(client.close);
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authStateProvider.overrideWith(_SignedIn.new),
          firestoreProvider.overrideWithValue(firestore),
          preferencesRepositoryProvider.overrideWithValue(preferences),
          preferencesBootstrapProvider.overrideWithValue(
            const PreferencesBootstrap(lastSearch: null, transportFilter: null),
          ),
          hostedSuggestionServiceProvider.overrideWithValue(
            HostedSuggestionService(client, 'http://localhost:18000'),
          ),
        ],
        child: const BusRouteHelperApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Where are you going today?'), findsOneWidget);
    await _select(tester, 0, 'Mexico');
    await tester.ensureVisible(find.widgetWithText(ListTile, 'Megenagna'));
    await tester.tap(find.widgetWithText(ListTile, 'Megenagna'));
    await tester.pumpAndSettle();
    await _waitFor(tester, find.textContaining('ETB 20'));
    await _waitFor(tester, find.textContaining('ETB 15'));
    expect(find.textContaining('ETB 20'), findsWidgets);
    expect(find.textContaining('ETB 15'), findsWidgets);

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
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Compare routes (2/2)'));
    await tester.pumpAndSettle();
    await _waitFor(tester, find.textContaining('Fare: ETB 20'));
    expect(find.textContaining('Fare: ETB 20'), findsOneWidget);
    expect(find.textContaining('Fare: ETB 15'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Hosted AI options'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Hosted AI options'));
    await tester.pumpAndSettle();
    expect(find.text('Hosted AI suggestions'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(hostedRequests, 0);
    await tester.tap(find.text('Hosted AI options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow and request'));
    await tester.pumpAndSettle();
    expect(hostedRequests, 1);
    expect(find.text('Local route suggestion'), findsOneWidget);
    expect(find.textContaining('Hosted AI is unavailable'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Hosted AI options'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Hosted AI options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use local only'));
    await tester.pumpAndSettle();
    expect(hostedRequests, 1);
    expect(
      (await SharedPreferences.getInstance()).getBool('preferences.ai_consent'),
      isFalse,
    );

    await tester.scrollUntilVisible(
      find.text('View details').first,
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('View details').first);
    await tester.pumpAndSettle();
    expect(find.text('Stops along this route'), findsOneWidget);
    await tester.tap(find.text('Save route'));
    await tester.pumpAndSettle();
    expect(find.text('Route saved.'), findsOneWidget);
    appRouter.go('/saved');
    await tester.pumpAndSettle();
    expect(find.textContaining('ETB 20'), findsWidgets);
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No saved routes yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
  });
}

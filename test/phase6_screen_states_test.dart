import 'dart:async';

import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_screen.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_view_providers.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_screen.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_view_providers.dart';
import 'package:bus_route_helper/features/search/presentation/home_screen.dart';
import 'package:bus_route_helper/features/search/presentation/results_screen.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SignedIn extends AuthNotifier {
  @override
  AppUser build() => const AppUser(uid: 'qa', email: 'qa@example.test');
}

class _SignedOut extends AuthNotifier {
  @override
  AppUser? build() => null;
}

const bootstrap = PreferencesBootstrap(lastSearch: null, transportFilter: null);

void main() {
  testWidgets('Home communicates loading, empty and failed stop queries', (
    tester,
  ) async {
    final pending = Completer<List<Stop>>();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authStateProvider.overrideWith(_SignedOut.new),
          preferencesBootstrapProvider.overrideWithValue(bootstrap),
          allStopsProvider.overrideWith((ref) => pending.future),
          popularStopsProvider.overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    pending.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('No stops available.'), findsOneWidget);
    expect(find.text('No popular destinations available.'), findsOneWidget);
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('failed'),
        retry: (_, _) => null,
        overrides: [
          authStateProvider.overrideWith(_SignedOut.new),
          preferencesBootstrapProvider.overrideWithValue(bootstrap),
          allStopsProvider.overrideWith(
            (ref) async => throw StateError('offline'),
          ),
          popularStopsProvider.overrideWith(
            (ref) async => throw StateError('offline'),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load stops. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Could not load destinations.'), findsOneWidget);
  });

  testWidgets('results distinguish no journeys from repository failure', (
    tester,
  ) async {
    for (final failed in [false, true]) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(failed),
          retry: (_, _) => null,
          overrides: [
            preferencesBootstrapProvider.overrideWithValue(bootstrap),
            journeyResultsProvider.overrideWith((ref) async {
              if (failed) throw StateError('database unavailable');
              return <BusRoute>[];
            }),
          ],
          child: const MaterialApp(home: ResultsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          failed
              ? 'Could not load routes.'
              : 'No routes found for this journey.',
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('compare and saved screens explain unavailable data', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          preferencesBootstrapProvider.overrideWithValue(bootstrap),
          compareEntriesProvider.overrideWith(
            (ref) async => throw StateError('offline'),
          ),
          compareJourneyNamesProvider.overrideWith(
            (ref) async => (from: 'A', to: 'B'),
          ),
        ],
        child: const MaterialApp(home: CompareScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load the routes.'), findsOneWidget);
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('saved-error'),
        retry: (_, _) => null,
        overrides: [
          authStateProvider.overrideWith(_SignedIn.new),
          savedEntriesProvider.overrideWith(
            (ref) async => throw StateError('permission denied'),
          ),
        ],
        child: const MaterialApp(home: SavedScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load saved routes. Please try again.'),
      findsOneWidget,
    );
  });
}

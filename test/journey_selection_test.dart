import 'dart:async';

import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/domain/last_search.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/search/presentation/home_screen.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut extends AuthNotifier {
  @override
  AppUser? build() => null;
}

class _Bootstrap extends Notifier<PreferencesBootstrap> {
  @override
  PreferencesBootstrap build() =>
      const PreferencesBootstrap(lastSearch: null, transportFilter: null);

  void updateFilter() {
    state = PreferencesBootstrap(
      lastSearch: state.lastSearch,
      transportFilter: TransportType.minibus,
    );
  }
}

final _bootstrapProvider = NotifierProvider<_Bootstrap, PreferencesBootstrap>(
  _Bootstrap.new,
);

const _stops = [
  Stop(id: 'a', name: 'Alpha', latitude: 9, longitude: 38),
  Stop(id: 'b', name: 'Beta', latitude: 9.1, longitude: 38),
  Stop(id: 'c', name: 'Gamma', latitude: 9.2, longitude: 38),
];

String _fieldText(WidgetTester tester, int index) {
  final menu = find.byType(DropdownMenu<String>).at(index);
  final field = find.descendant(of: menu, matching: find.byType(TextField));
  return tester.widget<TextField>(field).controller!.text;
}

Future<void> _select(WidgetTester tester, int index, String label) async {
  await tester.tap(find.byType(DropdownMenu<String>).at(index));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('desktop text editing cannot erase a selected destination', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesRepository(
      await SharedPreferences.getInstance(),
    );
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(_SignedOut.new),
        allStopsProvider.overrideWith((ref) async => _stops),
        popularStopsProvider.overrideWith((ref) async => <Stop>[]),
        preferencesRepositoryProvider.overrideWithValue(repository),
        preferencesBootstrapProvider.overrideWithValue(
          const PreferencesBootstrap(lastSearch: null, transportFilter: null),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await _select(tester, 0, 'Alpha');
    await _select(tester, 1, 'Beta');
    final field = find.descendant(
      of: find.byType(DropdownMenu<String>).last,
      matching: find.byType(TextField),
    );
    if (!tester.widget<TextField>(field).readOnly) {
      await tester.enterText(field, '');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }
    expect(tester.widget<TextField>(field).readOnly, isTrue);
    expect(_fieldText(tester, 1), 'Beta');
    expect(container.read(journeyQueryProvider), (fromId: 'a', toId: 'b'));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('selection survives changes, rebuilds and navigation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesRepository(
      await SharedPreferences.getInstance(),
    );
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(_SignedOut.new),
        allStopsProvider.overrideWith((ref) async => _stops),
        popularStopsProvider.overrideWith((ref) async => <Stop>[]),
        preferencesRepositoryProvider.overrideWithValue(repository),
        preferencesBootstrapProvider.overrideWith(
          (ref) => ref.watch(_bootstrapProvider),
        ),
      ],
    );
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(path: '/away', builder: (context, state) => const Scaffold()),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await _select(tester, 0, 'Alpha');
    await _select(tester, 1, 'Beta');
    expect(container.read(journeyQueryProvider), (fromId: 'a', toId: 'b'));
    expect(_fieldText(tester, 1), 'Beta');
    await _select(tester, 0, 'Gamma');
    expect(container.read(journeyQueryProvider), (fromId: 'c', toId: 'b'));
    expect(_fieldText(tester, 1), 'Beta');
    await _select(tester, 1, 'Alpha');
    expect(container.read(journeyQueryProvider), (fromId: 'c', toId: 'a'));
    expect(_fieldText(tester, 0), 'Gamma');

    container.read(_bootstrapProvider.notifier).updateFilter();
    await tester.pumpAndSettle();
    expect(container.read(journeyQueryProvider), (fromId: 'c', toId: 'a'));
    expect(_fieldText(tester, 1), 'Alpha');

    router.go('/away');
    await tester.pumpAndSettle();
    router.go('/');
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 0), 'Gamma');
    expect(_fieldText(tester, 1), 'Alpha');
    final saved = await repository.readLastSearch();
    expect(saved?.fromStopId, 'c');
    expect(saved?.toStopId, 'a');
  });

  testWidgets('restores saved IDs after asynchronous stops load', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesRepository(
      await SharedPreferences.getInstance(),
    );
    const saved = LastSearch(fromStopId: 'a', toStopId: 'b');
    await repository.writeLastSearch(saved);
    final loaded = Completer<List<Stop>>();
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(_SignedOut.new),
        allStopsProvider.overrideWith((ref) => loaded.future),
        popularStopsProvider.overrideWith((ref) async => <Stop>[]),
        preferencesRepositoryProvider.overrideWithValue(repository),
        preferencesBootstrapProvider.overrideWithValue(
          PreferencesBootstrap(
            lastSearch: await repository.readLastSearch(),
            transportFilter: null,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();
    expect(container.read(journeyQueryProvider), (fromId: 'a', toId: 'b'));
    expect(find.byType(DropdownMenu<String>), findsNothing);
    loaded.complete(_stops);
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 0), 'Alpha');
    expect(_fieldText(tester, 1), 'Beta');
  });
}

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
import 'package:bus_route_helper/features/search/presentation/stop_dropdown_entries.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut extends AuthNotifier {
  @override
  AppUser? build() => null;
}

const _stops = [
  Stop(
    id: 'node/7080440208',
    name: 'Mexico',
    latitude: 9.0104465,
    longitude: 38.7468219,
  ),
  Stop(
    id: 'node/10932115667',
    name: 'Mexico',
    latitude: 9.0104411,
    longitude: 38.7467607,
  ),
  Stop(
    id: 'node/11412861796',
    name: 'Mexico',
    latitude: 9.0113665,
    longitude: 38.7497526,
  ),
  Stop(
    id: 'node/11412861795',
    name: 'Bole Bridge',
    latitude: 8.98,
    longitude: 38.79,
  ),
];

void main() {
  test('entries group reviewed IDs and preserve distinct stops', () {
    final entries = stopDropdownEntries([..._stops, _stops.first]);
    expect(entries.map((entry) => entry.value), [
      'node/7080440208',
      'node/11412861796',
      'node/11412861795',
    ]);
    expect(entries.map((entry) => entry.label), [
      'Mexico',
      'Mexico \u00b7 SH072',
      'Bole Bridge',
    ]);
  });

  testWidgets('station selection persists and restores clean labels', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesRepository(
      await SharedPreferences.getInstance(),
    );

    ProviderContainer createContainer(
      LastSearch? lastSearch,
    ) => ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(_SignedOut.new),
        allStopsProvider.overrideWith((ref) async => [..._stops, _stops.first]),
        popularStopsProvider.overrideWith((ref) async => <Stop>[]),
        preferencesRepositoryProvider.overrideWithValue(repository),
        preferencesBootstrapProvider.overrideWithValue(
          PreferencesBootstrap(lastSearch: lastSearch, transportFilter: null),
        ),
      ],
    );

    final container = createContainer(null);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenu<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mexico').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenu<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mexico \u00b7 SH072').last);
    await tester.pumpAndSettle();
    expect(container.read(journeyQueryProvider), (
      fromId: 'node/7080440208',
      toId: 'node/11412861796',
    ));
    final saved = await repository.readLastSearch();
    expect(saved?.fromStopId, 'node/7080440208');
    expect(saved?.toStopId, 'node/11412861796');

    await tester.pumpWidget(const SizedBox.shrink());
    final restored = createContainer(saved);
    addTearDown(restored.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: restored,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields[0].controller?.text, 'Mexico');
    expect(fields[1].controller?.text, 'Mexico \u00b7 SH072');
  });
}

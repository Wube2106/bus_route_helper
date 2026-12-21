import 'package:bus_route_helper/features/preferences/domain/last_search.dart';
import 'package:bus_route_helper/features/preferences/domain/preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_bootstrap.dart';
import 'package:bus_route_helper/features/preferences/presentation/preferences_providers.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePreferencesRepository implements PreferencesRepository {
  LastSearch? lastSearch;
  TransportType? transportFilter;
  bool? aiConsent;

  @override
  Future<LastSearch?> readLastSearch() async => lastSearch;

  @override
  Future<void> writeLastSearch(LastSearch? search) async {
    lastSearch = search;
  }

  @override
  Future<TransportType?> readTransportFilter() async => transportFilter;

  @override
  Future<void> writeTransportFilter(TransportType? filter) async {
    transportFilter = filter;
  }

  @override
  Future<bool?> readAiConsent() async => aiConsent;

  @override
  Future<void> writeAiConsent(bool consent) async {
    aiConsent = consent;
  }
}

void main() {
  late FakePreferencesRepository repository;

  ProviderContainer createContainer(PreferencesBootstrap bootstrap) {
    return ProviderContainer(
      overrides: [
        preferencesRepositoryProvider.overrideWithValue(repository),
        preferencesBootstrapProvider.overrideWithValue(bootstrap),
      ],
    );
  }

  setUp(() {
    repository = FakePreferencesRepository();
  });

  test('restores the last search into journeyQueryProvider', () {
    final container = createContainer(
      const PreferencesBootstrap(
        lastSearch: LastSearch(
          fromStopId: 'mexico',
          toStopId: 'megenagna',
        ),
        transportFilter: null,
        aiConsent: null,
      ),
    );
    addTearDown(container.dispose);

    expect(
      container.read(journeyQueryProvider),
      (fromId: 'mexico', toId: 'megenagna'),
    );
  });

  test('persists a complete search when its destination is selected', () async {
    final container = createContainer(
      const PreferencesBootstrap(
        lastSearch: null,
        transportFilter: null,
        aiConsent: null,
      ),
    );
    addTearDown(container.dispose);

    container.read(journeyQueryProvider.notifier).setFrom('mexico');
    container.read(journeyQueryProvider.notifier).setTo('megenagna');

    // Allow the asynchronous repository write to finish.
    await Future<void>.delayed(Duration.zero);

    expect(repository.lastSearch?.fromStopId, 'mexico');
    expect(repository.lastSearch?.toStopId, 'megenagna');
  });

  test('restores the selected transport filter', () {
    final container = createContainer(
      const PreferencesBootstrap(
        lastSearch: null,
        transportFilter: TransportType.anbessa,
        aiConsent: null,
      ),
    );
    addTearDown(container.dispose);

    expect(container.read(typeFilterProvider), TransportType.anbessa);
  });

  test('persists a changed transport filter', () async {
    final container = createContainer(
      const PreferencesBootstrap(
        lastSearch: null,
        transportFilter: null,
        aiConsent: null,
      ),
    );
    addTearDown(container.dispose);

    container.read(typeFilterProvider.notifier).select(TransportType.minibus);

    await Future<void>.delayed(Duration.zero);

    expect(repository.transportFilter, TransportType.minibus);
  });

  test('restores AI consent separately from suggestion preference', () {
    final container = createContainer(
      const PreferencesBootstrap(
        lastSearch: null,
        transportFilter: null,
        aiConsent: false,
      ),
    );
    addTearDown(container.dispose);

    expect(container.read(aiConsentProvider), isFalse);
  });

  test('persists an explicit AI consent decision', () async {
    final container = createContainer(
      const PreferencesBootstrap(
        lastSearch: null,
        transportFilter: null,
        aiConsent: null,
      ),
    );
    addTearDown(container.dispose);

    await container.read(aiConsentProvider.notifier).setConsent(true);

    expect(repository.aiConsent, isTrue);
  });
}

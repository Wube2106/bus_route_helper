import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/preferences/domain/last_search.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;
  late SharedPreferencesRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = SharedPreferencesRepository(preferences);
  });

  group('Last search', () {
    test('returns null when no search is stored', () async {
      expect(await repository.readLastSearch(), isNull);
    });

    test('saves and restores both stop IDs', () async {
      const search = LastSearch(
        fromStopId: 'mexico',
        toStopId: 'megenagna',
      );

      await repository.writeLastSearch(search);

      expect(
        await repository.readLastSearch(),
        isA<LastSearch>()
            .having((value) => value.fromStopId, 'fromStopId', 'mexico')
            .having((value) => value.toStopId, 'toStopId', 'megenagna'),
      );
    });

    test('clears a saved search', () async {
      const search = LastSearch(
        fromStopId: 'mexico',
        toStopId: 'megenagna',
      );

      await repository.writeLastSearch(search);
      await repository.writeLastSearch(null);

      expect(await repository.readLastSearch(), isNull);
    });

    test('treats incomplete stored search as missing', () async {
      await preferences.setString(
        'preferences.last_search.from_stop_id',
        'mexico',
      );

      expect(await repository.readLastSearch(), isNull);
    });
  });

  group('Transport filter', () {
    test('returns null by default, representing All', () async {
      expect(await repository.readTransportFilter(), isNull);
    });

    test('saves and restores Minibus', () async {
      await repository.writeTransportFilter(TransportType.minibus);

      expect(
        await repository.readTransportFilter(),
        TransportType.minibus,
      );
    });

    test('saves and restores Anbessa', () async {
      await repository.writeTransportFilter(TransportType.anbessa);

      expect(
        await repository.readTransportFilter(),
        TransportType.anbessa,
      );
    });

    test('clears the filter when null is written', () async {
      await repository.writeTransportFilter(TransportType.minibus);
      await repository.writeTransportFilter(null);

      expect(await repository.readTransportFilter(), isNull);
    });

    test('safely handles an unknown stored transport name', () async {
      await preferences.setString(
        'preferences.transport_filter',
        'unknown_transport',
      );

      expect(await repository.readTransportFilter(), isNull);
      expect(
        preferences.getString('preferences.transport_filter'),
        isNull,
      );
    });
  });

  group('AI consent', () {
    test('returns null when the user has not decided', () async {
      expect(await repository.readAiConsent(), isNull);
    });

    test('saves accepted consent', () async {
      await repository.writeAiConsent(true);

      expect(await repository.readAiConsent(), isTrue);
    });

    test('saves declined consent', () async {
      await repository.writeAiConsent(false);

      expect(await repository.readAiConsent(), isFalse);
    });
  });
}

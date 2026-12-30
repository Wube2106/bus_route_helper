import 'package:bus_route_helper/features/compare/data/fake_suggestion_service.dart';
import 'package:bus_route_helper/features/compare/data/hosted_suggestion_service.dart';
import 'package:bus_route_helper/features/compare/domain/suggestion_service.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

RouteOption _option(String id, int stops, double? fare) => RouteOption(
  routeId: id,
  name: id,
  type: TransportType.minibus,
  stopCount: stops,
  fare: fare == null
      ? null
      : Fare(
          routeId: id,
          fromStopId: 'a',
          toStopId: 'b',
          amountEtb: fare,
          checkedOn: DateTime.utc(2026),
        ),
);

void main() {
  Future<Suggestion> suggest(
    Preference preference,
    List<RouteOption> options,
  ) => FakeSuggestionService().suggest(
    fromName: 'A',
    toName: 'B',
    preference: preference,
    options: options,
  );

  test('equal fares prefer fewer stops and explain a complete tie', () async {
    final shorter = _option('short', 3, 20);
    final longer = _option('long', 5, 20);
    expect(
      (await suggest(Preference.cheapest, [longer, shorter])).reason,
      contains('fewer stops'),
    );
    expect(
      (await suggest(Preference.cheapest, [
        shorter,
        _option('tie', 3, 20),
      ])).reason,
      contains('tied options'),
    );
  });

  test('fewest-stops ties qualify unknown fares and equal fares', () async {
    final known = _option('known', 3, 20);
    expect(
      (await suggest(Preference.fewestStops, [
        known,
        _option('unknown', 3, null),
      ])).reason,
      contains('other fare is unknown'),
    );
    expect(
      (await suggest(Preference.fewestStops, [
        known,
        _option('tie', 3, 20),
      ])).reason,
      contains('one of the options'),
    );
    expect(
      (await suggest(Preference.fewestStops, [
        _option('a', 3, null),
        _option('b', 3, null),
      ])).reason,
      contains('one of the options'),
    );
  });

  test(
    'hosted request requires a journey and falls back on transport failure',
    () async {
      final client = MockClient((_) async => throw StateError('offline'));
      addTearDown(client.close);
      final service = HostedSuggestionService(client, 'http://localhost:18000');
      final options = [_option('known', 3, 20)];
      await expectLater(
        service.suggest(
          fromName: 'A',
          toName: 'B',
          preference: Preference.cheapest,
          options: options,
        ),
        throwsA(isA<SuggestionException>()),
      );
      final result = await service.suggest(
        fromName: 'A',
        toName: 'B',
        fromStopId: 'a',
        toStopId: 'b',
        preference: Preference.cheapest,
        options: options,
      );
      expect(result.hosted, isFalse);
      expect(result.notice, contains('unavailable'));
    },
  );
}

import 'package:bus_route_helper/features/compare/data/fake_suggestion_service.dart';
import 'package:bus_route_helper/features/compare/domain/suggestion_service.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

final _date = DateTime(2026, 12, 25);

final anbessa = RouteOption(
  routeId: 'a',
  name: 'Anbessa route',
  type: TransportType.anbessa,
  stopCount: 4,
  fare: Fare(
    routeId: 'a',
    fromStopId: 'from',
    toStopId: 'to',
    amountEtb: 20,
    checkedOn: _date,
  ),
);

final minibus = RouteOption(
  routeId: 'm',
  name: 'Minibus route',
  type: TransportType.minibus,
  stopCount: 4,
  fare: Fare(
    routeId: 'm',
    fromStopId: 'from',
    toStopId: 'to',
    amountEtb: 30,
    checkedOn: _date,
  ),
);

const noFare = RouteOption(
  routeId: 'n',
  name: 'Route without fare',
  type: TransportType.minibus,
  stopCount: 3,
  fare: null,
);

void main() {
  final service = FakeSuggestionService();

  Future<Suggestion> ask(Preference preference, List<RouteOption> options) =>
      service.suggest(
        fromName: 'A',
        toName: 'B',
        preference: preference,
        options: options,
      );

  test('cheapest picks the lowest recorded fare and qualifies it', () async {
    final suggestion = await ask(Preference.cheapest, [minibus, anbessa]);
    expect(suggestion.routeId, 'a');
    expect(suggestion.reason, contains('lowest recorded fare'));
    expect(suggestion.reason, contains('ETB 20'));
  });

  test('cheapest warns when another route has no recorded fare', () async {
    final suggestion = await ask(Preference.cheapest, [anbessa, noFare]);
    expect(suggestion.routeId, 'a');
    expect(suggestion.reason, contains('may not be the cheapest overall'));
  });

  test(
    'cheapest warns about unknown fares when recorded fares are tied',
    () async {
      final tiedRoute = RouteOption(
        routeId: 't',
        name: 'Tied route',
        type: TransportType.anbessa,
        stopCount: 4,
        fare: Fare(
          routeId: 't',
          fromStopId: 'from',
          toStopId: 'to',
          amountEtb: 20,
          checkedOn: _date,
        ),
      );

      final suggestion = await ask(Preference.cheapest, [
        anbessa,
        tiedRoute,
        noFare,
      ]);

      expect(suggestion.routeId, 'a');
      expect(suggestion.reason, contains('recorded fares'));
      expect(suggestion.reason, contains('may not be the cheapest overall'));
    },
  );

  test('cheapest fails clearly when no route has a recorded fare', () {
    expect(
      ask(Preference.cheapest, [noFare]),
      throwsA(isA<SuggestionException>()),
    );
  });

  test('fewest stops prioritizes stop count over fare', () async {
    final suggestion = await ask(Preference.fewestStops, [anbessa, noFare]);
    expect(suggestion.routeId, 'n');
    expect(suggestion.reason, contains('fewest stops'));
  });

  test(
    'fewest stops uses recorded fare only to break a stop-count tie',
    () async {
      final suggestion = await ask(Preference.fewestStops, [minibus, anbessa]);
      expect(suggestion.routeId, 'a');
      expect(suggestion.reason, contains('same number of stops'));
      expect(suggestion.reason, contains('ETB 20'));
    },
  );

  test('either preference does not claim an objective best route', () async {
    final suggestion = await ask(Preference.none, [minibus, anbessa]);
    expect(suggestion.routeId, 'm');
    expect(suggestion.reason, contains('No particular preference was applied'));
  });

  test('no options throws a SuggestionException', () {
    expect(ask(Preference.cheapest, []), throwsA(isA<SuggestionException>()));
  });
}

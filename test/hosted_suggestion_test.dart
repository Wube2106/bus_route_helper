import 'dart:async';
import 'dart:convert';

import 'package:bus_route_helper/features/compare/data/hosted_suggestion_service.dart';
import 'package:bus_route_helper/features/compare/domain/suggestion_service.dart';
import 'package:bus_route_helper/features/compare/presentation/ai_consent_provider.dart';
import 'package:bus_route_helper/features/compare/presentation/compare_providers.dart';
import 'package:bus_route_helper/features/compare/presentation/suggestion_controller.dart';
import 'package:bus_route_helper/features/compare/presentation/suggestion_providers.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/seeded_database.dart';

const a24 = 'anbessa_gtfs_10466290';
const krk = 'minibus_gtfs_15912956';
const options = [
  RouteOption(
    routeId: a24,
    name: 'A24',
    type: TransportType.anbessa,
    stopCount: 4,
    fare: null,
  ),
  RouteOption(
    routeId: krk,
    name: 'Tx KRK 002',
    type: TransportType.minibus,
    stopCount: 4,
    fare: null,
  ),
];

class _Query extends JourneyQueryNotifier {
  @override
  JourneyQuery build() => (fromId: 'node/7080440208', toId: 'node/7080440203');
}

class _Hosted implements SuggestionService {
  int calls = 0;
  @override
  Future<Suggestion> suggest({
    required String fromName,
    required String toName,
    required Preference preference,
    required List<RouteOption> options,
    String? fromStopId,
    String? toStopId,
  }) async {
    calls++;
    return const Suggestion(
      routeId: a24,
      reason: 'Hosted result',
      hosted: true,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'hosted client sends only IDs and preference and validates response',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/ai/suggestion');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(
          body.keys,
          unorderedEquals([
            'fromStopId',
            'toStopId',
            'routeIds',
            'preference',
            'consent',
          ]),
        );
        expect(body['routeIds'], [a24, krk]);
        expect(body['consent'], true);
        return http.Response(
          jsonEncode({
            'routeId': a24,
            'reason': 'Recorded fare',
            'source': 'hosted',
          }),
          200,
        );
      });
      final result =
          await HostedSuggestionService(
            client,
            'http://localhost:8000',
          ).suggest(
            fromName: 'Mexico',
            toName: 'Megenagna',
            preference: Preference.none,
            options: options,
            fromStopId: 'node/7080440208',
            toStopId: 'node/7080440203',
          );
      expect(result.hosted, true);
      expect(result.routeId, a24);
    },
  );

  for (final response in [
    http.Response('unavailable', 503),
    http.Response('not json', 200),
    http.Response('{"routeId":"invented","reason":"x","source":"hosted"}', 200),
  ]) {
    test(
      'falls back locally for rejected response ${response.statusCode} ${response.body}',
      () async {
        final service = HostedSuggestionService(
          MockClient((_) async => response),
          'http://localhost:8000',
        );
        final result = await service.suggest(
          fromName: 'Mexico',
          toName: 'Megenagna',
          preference: Preference.none,
          options: options,
          fromStopId: 'a',
          toStopId: 'b',
        );
        expect(result.hosted, false);
        expect(result.notice, isNotNull);
      },
    );
  }

  test('provider errors keep their cause when falling back locally', () async {
    final responses = <(http.Response, String)>[
      (
        http.Response('{"detail":{"code":"provider_rate_limited"}}', 503),
        'rate limited',
      ),
      (
        http.Response('{"detail":{"code":"provider_unavailable"}}', 503),
        'not configured or is unavailable',
      ),
      (
        http.Response('{"detail":{"code":"provider_timeout"}}', 504),
        'timed out',
      ),
      (
        http.Response('{"detail":{"code":"invalid_provider_response"}}', 502),
        'could not be validated',
      ),
    ];

    for (final (response, expectedNotice) in responses) {
      final result =
          await HostedSuggestionService(
            MockClient((_) async => response),
            'https://example.test',
          ).suggest(
            fromName: 'Mexico',
            toName: 'Megenagna',
            preference: Preference.none,
            options: options,
            fromStopId: 'node/7080440208',
            toStopId: 'node/7080440203',
          );
      expect(result.hosted, isFalse);
      expect(result.notice, contains(expectedNotice));
    }
  });

  test(
    'timeout and invalid success body show distinct local fallback notices',
    () async {
      final timeout = HostedSuggestionService(
        MockClient((_) async => throw TimeoutException('slow')),
        'https://example.test',
      );
      final timedOut = await timeout.suggest(
        fromName: 'Mexico',
        toName: 'Megenagna',
        preference: Preference.none,
        options: options,
        fromStopId: 'node/7080440208',
        toStopId: 'node/7080440203',
      );
      expect(timedOut.notice, contains('timed out'));

      final invalid = HostedSuggestionService(
        MockClient((_) async => http.Response('not json', 200)),
        'https://example.test',
      );
      final invalidResponse = await invalid.suggest(
        fromName: 'Mexico',
        toName: 'Megenagna',
        preference: Preference.none,
        options: options,
        fromStopId: 'node/7080440208',
        toStopId: 'node/7080440203',
      );
      expect(invalidResponse.notice, contains('invalid response'));
    },
  );

  test(
    'connection errors point to the API URL and CORS configuration',
    () async {
      final result =
          await HostedSuggestionService(
            MockClient((_) async => throw http.ClientException('offline')),
            'https://example.test',
          ).suggest(
            fromName: 'Mexico',
            toName: 'Megenagna',
            preference: Preference.none,
            options: options,
            fromStopId: 'node/7080440208',
            toStopId: 'node/7080440203',
          );

      expect(result.notice, contains('API URL'));
      expect(result.notice, contains('CORS'));
    },
  );

  test('consent is off by default, persists, and can be revoked', () async {
    SharedPreferences.setMockInitialValues({});
    final db = await createSeededTestDatabase();
    addTearDown(db.close);
    final hosted = _Hosted();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        journeyQueryProvider.overrideWith(_Query.new),
        hostedSuggestionServiceProvider.overrideWithValue(hosted),
      ],
    );
    addTearDown(container.dispose);
    expect(await container.read(aiConsentProvider.future), false);
    container.read(compareSelectionProvider.notifier)
      ..toggle(a24)
      ..toggle(krk);
    await container.read(suggestionControllerProvider.future);
    final controller = container.read(suggestionControllerProvider.notifier);
    await controller.request(hosted: true);
    expect(hosted.calls, 0);
    expect(
      container.read(suggestionControllerProvider).requireValue!.hosted,
      false,
    );
    await container.read(aiConsentProvider.notifier).setConsent(true);
    await controller.request(hosted: true);
    expect(hosted.calls, 1);
    expect(
      container.read(suggestionControllerProvider).requireValue!.hosted,
      true,
    );
    await container.read(aiConsentProvider.notifier).setConsent(false);
    await controller.request(hosted: true);
    expect(hosted.calls, 1);
    expect(
      (await SharedPreferences.getInstance()).getBool('preferences.ai_consent'),
      false,
    );
  });
}

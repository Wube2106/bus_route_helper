import 'dart:io';

import 'package:bus_route_helper/features/auth/data/firebase_auth_repository.dart';
import 'package:bus_route_helper/features/auth/domain/auth_repository.dart';
import 'package:bus_route_helper/features/preferences/data/shared_preferences_repository.dart';
import 'package:bus_route_helper/features/routes/data/remote/route_api_data_source.dart';
import 'package:bus_route_helper/features/routes/data/fallback_route_repository.dart';
import 'package:bus_route_helper/features/routes/data/in_memory_route_repository.dart';
import 'package:bus_route_helper/features/routes/data/rest_route_repository.dart';
import 'package:bus_route_helper/features/routes/data/sample_data.dart';
import 'package:bus_route_helper/features/saved/data/firestore_saved_routes_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/seeded_database.dart';

import 'package:bus_route_helper/features/routes/data/drift_route_repository.dart';

class _FailingAuth extends Fake implements FirebaseAuth {
  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: 'network-request-failed');

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: 'weak-password');

  @override
  Future<void> signOut() async =>
      throw FirebaseAuthException(code: 'invalid-credential');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('auth failures give actionable messages for each operation', () async {
    final repository = FirebaseAuthRepository(_FailingAuth());
    await expectLater(
      repository.signIn('test@example.com', 'password'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('Network'),
        ),
      ),
    );
    await expectLater(
      repository.register('test@example.com', 'password'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('stronger'),
        ),
      ),
    );
    await expectLater(
      repository.signOut(),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('Invalid'),
        ),
      ),
    );
  });

  test(
    'REST connection failures and invalid responses remain distinguishable',
    () async {
      for (final (handler, code)
          in <(Future<http.Response> Function(http.Request), String)>[
            (
              (_) async => throw const SocketException('offline'),
              'connection_error',
            ),
            (
              (_) async => throw http.ClientException('offline'),
              'connection_error',
            ),
            ((_) async => http.Response('[]', 200), 'invalid_response'),
            (
              (_) async => http.Response('{"items":null}', 200),
              'invalid_response',
            ),
            (
              (_) async =>
                  http.Response('{"detail":{"code":"server_error"}}', 500),
              'server_error',
            ),
          ]) {
        final client = MockClient(handler);
        addTearDown(client.close);
        final api = RouteApiDataSource(
          client: client,
          baseUrl: 'http://localhost:18000',
        );
        await expectLater(
          api.getRoutes(),
          throwsA(isA<RouteApiException>().having((e) => e.code, 'code', code)),
        );
      }
    },
  );

  test('corrupt saved documents fail instead of inventing a journey', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore
        .collection('users')
        .doc('owner')
        .collection('saved_routes')
        .doc('broken')
        .set({'routeId': 'r1', 'boardStopId': 42});
    final repository = FirestoreSavedRoutesRepository(
      firestore: firestore,
      uid: 'owner',
    );
    await expectLater(repository.all(), throwsA(isA<TypeError>()));
  });

  test(
    'Firestore saved-route errors map to useful environment-neutral messages',
    () {
      final cases = <(String, String)>[
        ('permission-denied', 'denied access'),
        ('unauthenticated', 'sign-in has expired'),
        ('unavailable', 'Check your connection'),
        ('deadline-exceeded', 'Check your connection'),
        ('network-request-failed', 'Check your connection'),
        ('cancelled', 'request was cancelled'),
        ('unknown-code', 'could not complete'),
      ];

      for (final (code, expectedMessage) in cases) {
        final error = FirestoreSavedRoutesRepository.mapFirebaseError(
          FirebaseException(plugin: 'cloud_firestore', code: code),
        );
        expect(error.message, contains(expectedMessage), reason: code);
        expect(error.message, isNot(contains('emulator')), reason: code);
      }
    },
  );

  test('invalid stored preference types are cleared safely', () async {
    SharedPreferences.setMockInitialValues({
      'preferences.last_search.from_stop_id': 42,
      'preferences.last_search.to_stop_id': 'b',
      'preferences.transport_filter': 42,
    });
    final preferences = await SharedPreferences.getInstance();
    final repository = SharedPreferencesRepository(preferences);
    expect(await repository.readLastSearch(), isNull);
    expect(await repository.readTransportFilter(), isNull);
    expect(preferences.getKeys(), isEmpty);
  });

  test('closed local database reports failure to its caller', () async {
    final database = await createSeededTestDatabase();
    final repository = DriftRouteRepository(database);
    expect(await repository.searchStops('Mexico'), isNotEmpty);
    await database.close();
    await expectLater(repository.searchStops('Mexico'), throwsA(anything));
  });

  test('all route lookups remain available when REST is offline', () async {
    final client = MockClient(
      (_) async => throw const SocketException('offline'),
    );
    addTearDown(client.close);
    final local = InMemoryRouteRepository();
    final repository = FallbackRouteRepository(
      remote: RestRouteRepository(
        RouteApiDataSource(client: client, baseUrl: 'http://localhost:18000'),
      ),
      local: local,
    );
    final route = sampleRoutes.first;
    final stops = await local.stopsOfRoute(route.id);
    final first = stops.first.id;
    final last = stops.last.id;
    expect(await repository.popularStops(), await local.popularStops());
    expect(
      await repository.searchStops(stops.first.name),
      await local.searchStops(stops.first.name),
    );
    expect(await repository.stopById(first), stops.first);
    expect(await repository.routeById(route.id), route);
    expect(
      await repository.findRoutes(boardStopId: first, alightStopId: last),
      isNotEmpty,
    );
    expect(await repository.stopsOfRoute(route.id), stops);
    expect(
      await repository.stopsForJourney(
        routeId: route.id,
        boardStopId: first,
        alightStopId: last,
      ),
      stops,
    );
    expect(await repository.shapePointsOfRoute(route.id), isEmpty);
    expect(
      await repository.fareFor(
        routeId: route.id,
        fromStopId: first,
        toStopId: last,
      ),
      await local.fareFor(routeId: route.id, fromStopId: first, toStopId: last),
    );
  });
}

import 'dart:async';

import 'package:bus_route_helper/core/router.dart';
import 'package:bus_route_helper/features/auth/domain/app_user.dart';
import 'package:bus_route_helper/features/auth/presentation/auth_providers.dart';
import 'package:bus_route_helper/features/routes/data/in_memory_route_repository.dart';
import 'package:bus_route_helper/features/routes/domain/models.dart';
import 'package:bus_route_helper/features/routes/presentation/providers.dart';
import 'package:bus_route_helper/features/saved/domain/saved_route.dart';
import 'package:bus_route_helper/features/saved/domain/saved_routes_repository.dart';
import 'package:bus_route_helper/features/saved/presentation/saved_providers.dart';
import 'package:bus_route_helper/features/search/presentation/search_providers.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

const a24 = 'anbessa_gtfs_10466290';
const krk = 'minibus_gtfs_15912956';
const mexico = 'node/7080440208';
const megenagna = 'node/7080440203';
const krkMexico = 'node/10932115667';
const krkMegenagna = 'node/10929412719';

class _Auth extends AuthNotifier {
  @override
  AppUser? build() => null;

  @override
  Future<void> signIn(String email, String password) async {
    state = AppUser(uid: email, email: email);
  }

  void switchUser(String email) => state = AppUser(uid: email, email: email);
}

class _Query extends JourneyQueryNotifier {
  @override
  JourneyQuery build() => (fromId: mexico, toId: megenagna);
}

class _Routes extends InMemoryRouteRepository {
  @override
  Future<BusRoute?> routeById(String id) async => switch (id) {
    a24 => const BusRoute(id: a24, name: 'A24', type: TransportType.anbessa),
    krk => const BusRoute(
      id: krk,
      name: 'Tx KRK 002',
      type: TransportType.minibus,
    ),
    _ => null,
  };

  @override
  Future<Stop?> stopById(String id) async => switch (id) {
    mexico ||
    krkMexico => Stop(id: id, name: 'Mexico', latitude: 9, longitude: 38),
    megenagna || krkMegenagna => Stop(
      id: id,
      name: 'Megenagna',
      latitude: 9.1,
      longitude: 38.1,
    ),
    _ => null,
  };

  @override
  Future<List<Stop>> stopsOfRoute(String routeId) async => [
    (await stopById(routeId == krk ? krkMexico : mexico))!,
    (await stopById(routeId == krk ? krkMegenagna : megenagna))!,
  ];

  @override
  Future<Fare?> fareFor({
    required String routeId,
    required String fromStopId,
    required String toStopId,
  }) async => Fare(
    routeId: routeId,
    fromStopId: fromStopId,
    toStopId: toStopId,
    amountEtb: routeId == a24 ? 20 : 15,
    checkedOn: DateTime.utc(2026),
  );
}

class _DelayedRepository implements SavedRoutesRepository {
  final pending = Completer<void>();
  @override
  Future<List<SavedRoute>> all() async => [];
  @override
  Future<void> add(SavedRoute route) => pending.future;
  @override
  Future<void> remove(SavedRoute route) async {}
}

List<Override> _overrides(FakeFirebaseFirestore firestore) => [
  authStateProvider.overrideWith(_Auth.new),
  journeyQueryProvider.overrideWith(_Query.new),
  routeRepositoryProvider.overrideWithValue(_Routes()),
  firestoreProvider.overrideWithValue(firestore),
];

void main() {
  testWidgets(
    'sign in resumes saving, list refreshes, duplicate and removal work',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      appRouter.go('/route/$a24');
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(firestore),
          child: MaterialApp.router(routerConfig: appRouter),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save route'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'first@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'password123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Route saved.'), findsOneWidget);
      final first = await firestore
          .collection('users')
          .doc('first@example.com')
          .collection('saved_routes')
          .get();
      expect(first.docs.single.data()['routeId'], a24);
      expect(first.docs.single.data()['boardStopId'], mexico);

      appRouter.go('/route/$krk');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save route'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save route'));
      await tester.pumpAndSettle();
      appRouter.go('/saved');
      await tester.pumpAndSettle();
      expect(find.text('A24'), findsOneWidget);
      expect(find.text('Tx KRK 002'), findsOneWidget);
      expect(find.textContaining('ETB 20'), findsOneWidget);
      expect(find.textContaining('ETB 15'), findsOneWidget);
      final docs = await firestore
          .collection('users')
          .doc('first@example.com')
          .collection('saved_routes')
          .get();
      expect(docs.docs, hasLength(2));
      expect(
        docs.docs.map((d) => d.data()['boardStopId']),
        contains(krkMexico),
      );
      await tester.tap(find.byTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(find.text('A24'), findsNothing);
      expect(find.text('Tx KRK 002'), findsOneWidget);
    },
  );

  test(
    'saved documents reload in a new container and remain user scoped',
    () async {
      final firestore = FakeFirebaseFirestore();
      final first = ProviderContainer(overrides: _overrides(firestore));
      await first
          .read(authStateProvider.notifier)
          .signIn('first@example.com', 'password');
      await first.read(savedRoutesProvider.future);
      final saved = SavedRoute(
        routeId: krk,
        boardStopId: krkMexico,
        alightStopId: krkMegenagna,
        createdAt: DateTime.utc(2026),
      );
      await first.read(savedRoutesProvider.notifier).add(saved);
      expect(first.read(savedRoutesProvider).requireValue.single.routeId, krk);
      first.dispose();

      final restarted = ProviderContainer(overrides: _overrides(firestore));
      addTearDown(restarted.dispose);
      await restarted
          .read(authStateProvider.notifier)
          .signIn('first@example.com', 'password');
      final reloaded = (await restarted.read(savedRoutesProvider.future))
          .single;
      expect(reloaded.routeId, saved.routeId);
      expect(reloaded.boardStopId, saved.boardStopId);
      expect(reloaded.alightStopId, saved.alightStopId);
      expect(reloaded.createdAt.isAtSameMomentAs(saved.createdAt), isTrue);
      (restarted.read(authStateProvider.notifier) as _Auth).switchUser(
        'second@example.com',
      );
      expect(await restarted.read(savedRoutesProvider.future), isEmpty);
    },
  );

  testWidgets('pending write shows progress and failure never shows success', (
    tester,
  ) async {
    final repo = _DelayedRepository();
    appRouter.go('/route/$a24');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ..._overrides(FakeFirebaseFirestore()),
          savedRoutesRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await container
        .read(authStateProvider.notifier)
        .signIn('first@example.com', 'password');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save route'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    expect(find.text('Route saved.'), findsNothing);
    repo.pending.completeError(StateError('permission denied'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save this route. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Route saved.'), findsNothing);
  });
}

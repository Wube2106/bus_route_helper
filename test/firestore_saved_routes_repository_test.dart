import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bus_route_helper/features/saved/data/firestore_saved_routes_repository.dart';
import 'package:bus_route_helper/features/saved/domain/saved_route.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreSavedRoutesRepository repository;

  const userId = 'user-123';

  final savedRoute = SavedRoute(
    routeId: 'r1',
    boardStopId: 'mexico',
    alightStopId: 'bole',
    createdAt: DateTime.utc(2026, 12, 20),
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();

    repository = FirestoreSavedRoutesRepository(
      firestore: firestore,
      uid: userId,
    );
  });

  group('FirestoreSavedRoutesRepository', () {
    test(
      'GTFS stop IDs remain in the user collection and can be removed',
      () async {
        final gtfsRoute = SavedRoute(
          routeId: 'minibus_gtfs_15912956',
          boardStopId: 'node/10932115667',
          alightStopId: 'node/10929412719',
          createdAt: DateTime.utc(2026, 12, 30),
        );
        await repository.add(gtfsRoute);
        await repository.add(gtfsRoute);
        final collection = await firestore
            .collection('users')
            .doc(userId)
            .collection('saved_routes')
            .get();
        expect(collection.docs, hasLength(1));
        expect(collection.docs.single.id, isNot(contains('/')));
        expect(
          (await repository.all()).single.boardStopId,
          gtfsRoute.boardStopId,
        );
        await repository.remove(gtfsRoute);
        expect(await repository.all(), isEmpty);
      },
    );

    test('returns an empty list when user has no saved routes', () async {
      expect(await repository.all(), isEmpty);
    });

    test('adds and retrieves a saved route', () async {
      await repository.add(savedRoute);

      final result = await repository.all();

      expect(result, hasLength(1));
      expect(result.single.routeId, savedRoute.routeId);
      expect(result.single.boardStopId, savedRoute.boardStopId);
      expect(result.single.alightStopId, savedRoute.alightStopId);
      expect(
        result.single.createdAt.isAtSameMomentAs(savedRoute.createdAt),
        isTrue,
      );
    });

    test('does not create duplicates for the same route and stops', () async {
      await repository.add(savedRoute);
      await repository.add(savedRoute);

      expect(await repository.all(), hasLength(1));
    });

    test('removes a saved route', () async {
      await repository.add(savedRoute);
      await repository.remove(savedRoute);

      expect(await repository.all(), isEmpty);
    });

    test('keeps saved routes isolated between users', () async {
      final otherUserRepository = FirestoreSavedRoutesRepository(
        firestore: firestore,
        uid: 'user-456',
      );

      await repository.add(savedRoute);

      expect(await repository.all(), hasLength(1));
      expect(await otherUserRepository.all(), isEmpty);
    });
  });
}

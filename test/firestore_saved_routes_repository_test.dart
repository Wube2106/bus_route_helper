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

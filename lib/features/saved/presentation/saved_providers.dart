import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/firestore_saved_routes_repository.dart';
import '../data/in_memory_saved_routes_repository.dart';
import '../domain/saved_route.dart';
import '../domain/saved_routes_repository.dart';

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final savedRoutesRepositoryProvider = Provider<SavedRoutesRepository>((ref) {
  final user = ref.watch(authStateProvider);

  if (user == null) {
    return InMemorySavedRoutesRepository();
  }

  return FirestoreSavedRoutesRepository(
    firestore: ref.watch(firestoreProvider),
    uid: user.uid,
  );
});

class SavedRoutesNotifier extends AsyncNotifier<List<SavedRoute>> {
  @override
  Future<List<SavedRoute>> build() =>
      ref.watch(savedRoutesRepositoryProvider).all();

  bool _sameJourney(SavedRoute a, SavedRoute b) =>
      a.routeId == b.routeId &&
      a.boardStopId == b.boardStopId &&
      a.alightStopId == b.alightStopId;

  Future<void> add(SavedRoute route) async {
    if (ref.read(authStateProvider) == null) {
      throw StateError('Sign in to manage saved routes.');
    }
    final repository = ref.read(savedRoutesRepositoryProvider);
    await future;
    await repository.add(route);
    if (!ref.mounted ||
        !identical(repository, ref.read(savedRoutesRepositoryProvider))) {
      throw StateError('The signed-in account changed.');
    }
    final items = state.value ?? const <SavedRoute>[];
    state = AsyncData([
      for (final item in items)
        if (!_sameJourney(item, route)) item,
      route,
    ]);
  }

  Future<void> remove(SavedRoute route) async {
    if (ref.read(authStateProvider) == null) {
      throw StateError('Sign in to manage saved routes.');
    }
    final repository = ref.read(savedRoutesRepositoryProvider);
    await future;
    await repository.remove(route);
    if (!ref.mounted ||
        !identical(repository, ref.read(savedRoutesRepositoryProvider))) {
      throw StateError('The signed-in account changed.');
    }
    state = AsyncData([
      for (final item in state.value ?? const <SavedRoute>[])
        if (!_sameJourney(item, route)) item,
    ]);
  }
}

final savedRoutesProvider =
    AsyncNotifierProvider<SavedRoutesNotifier, List<SavedRoute>>(
      SavedRoutesNotifier.new,
    );

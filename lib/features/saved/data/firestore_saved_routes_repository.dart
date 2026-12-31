import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/saved_route.dart';
import '../domain/saved_routes_repository.dart';

class FirestoreSavedRoutesRepository implements SavedRoutesRepository {
  FirestoreSavedRoutesRepository({
    required FirebaseFirestore firestore,
    required String uid,
  }) : _collection = firestore
           .collection('users')
           .doc(uid)
           .collection('saved_routes');

  final CollectionReference<Map<String, dynamic>> _collection;

  static SavedRoutesException mapFirebaseError(FirebaseException error) {
    final message = switch (error.code) {
      'permission-denied' => 'Firestore denied access to saved routes. Check the signed-in account and security rules.',
      'unauthenticated' =>
        'Your sign-in has expired. Sign in again to access saved routes.',
      'unavailable' || 'deadline-exceeded' || 'network-request-failed' =>
        'Cannot connect to Firestore. Check your connection and try again.',
      'cancelled' => 'The Firestore request was cancelled. Please try again.',
      _ => 'Firestore could not complete the saved-routes request. Please try again.',
    };
    return SavedRoutesException(message);
  }

  String _documentId(SavedRoute route) => Uri.encodeComponent(
    '${route.routeId}_${route.boardStopId}_${route.alightStopId}',
  );

  @override
  Future<List<SavedRoute>> all() async {
    try {
      final snapshot = await _collection.get();

      return snapshot.docs.map((doc) {
        final data = doc.data();

        return SavedRoute(
          routeId: data['routeId'] as String,
          boardStopId: data['boardStopId'] as String,
          alightStopId: data['alightStopId'] as String,
          createdAt: (data['createdAt'] as Timestamp).toDate(),
        );
      }).toList();
    } on FirebaseException catch (error) {
      throw mapFirebaseError(error);
    }
  }

  @override
  Future<void> add(SavedRoute route) async {
    try {
      await _collection.doc(_documentId(route)).set({
        'routeId': route.routeId,
        'boardStopId': route.boardStopId,
        'alightStopId': route.alightStopId,
        'createdAt': Timestamp.fromDate(route.createdAt),
      });
    } on FirebaseException catch (error) {
      throw mapFirebaseError(error);
    }
  }

  @override
  Future<void> remove(SavedRoute route) async {
    try {
      await _collection.doc(_documentId(route)).delete();
    } on FirebaseException catch (error) {
      throw mapFirebaseError(error);
    }
  }
}

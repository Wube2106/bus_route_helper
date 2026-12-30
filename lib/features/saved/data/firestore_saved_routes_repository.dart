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

  String _documentId(SavedRoute route) => Uri.encodeComponent(
    '${route.routeId}_${route.boardStopId}_${route.alightStopId}',
  );

  @override
  Future<List<SavedRoute>> all() async {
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
  }

  @override
  Future<void> add(SavedRoute route) async {
    await _collection.doc(_documentId(route)).set({
      'routeId': route.routeId,
      'boardStopId': route.boardStopId,
      'alightStopId': route.alightStopId,
      'createdAt': Timestamp.fromDate(route.createdAt),
    });
  }

  @override
  Future<void> remove(SavedRoute route) async {
    await _collection.doc(_documentId(route)).delete();
  }
}

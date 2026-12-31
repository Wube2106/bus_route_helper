import 'saved_route.dart';

/// A saved-routes failure with a message that can be shown to the user.
class SavedRoutesException implements Exception {
  const SavedRoutesException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class SavedRoutesRepository {
  Future<List<SavedRoute>> all();
  Future<void> add(SavedRoute route);
  Future<void> remove(SavedRoute route);
}

import 'package:drift/drift.dart';

class BusRoutes extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get type => text()();

  @override
  Set<Column> get primaryKey => {id};
}

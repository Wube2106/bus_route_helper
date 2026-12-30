import 'package:drift/drift.dart';

import 'bus_routes_table.dart';

class RouteShapePoints extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get routeId =>
      text().references(BusRoutes, #id, onDelete: KeyAction.cascade)();

  IntColumn get position => integer()();

  RealColumn get latitude => real()();

  RealColumn get longitude => real()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {routeId, position},
  ];
}

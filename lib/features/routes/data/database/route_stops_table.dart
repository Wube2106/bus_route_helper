import 'package:drift/drift.dart';

import 'bus_routes_table.dart';
import 'stops_table.dart';

class RouteStops extends Table {
  TextColumn get routeId => text().references(
        BusRoutes,
        #id,
        onDelete: KeyAction.cascade,
      )();

  TextColumn get stopId => text().references(
        Stops,
        #id,
        onDelete: KeyAction.restrict,
      )();

  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {routeId, stopId};

  @override
  List<Set<Column>> get uniqueKeys => [
        {routeId, position},
      ];
}

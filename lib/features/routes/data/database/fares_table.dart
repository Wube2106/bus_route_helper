import 'package:drift/drift.dart';

import 'bus_routes_table.dart';
import 'stops_table.dart';

class Fares extends Table {
  TextColumn get routeId => text().references(
        BusRoutes,
        #id,
        onDelete: KeyAction.cascade,
      )();

  @ReferenceName('faresFromStop')
  TextColumn get fromStopId => text().references(
        Stops,
        #id,
        onDelete: KeyAction.restrict,
      )();

  @ReferenceName('faresToStop')
  TextColumn get toStopId => text().references(
        Stops,
        #id,
        onDelete: KeyAction.restrict,
      )();

  RealColumn get amountEtb => real()();

  DateTimeColumn get checkedOn => dateTime()();

  @override
  Set<Column> get primaryKey => {
        routeId,
        fromStopId,
        toStopId,
      };
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StopsTable extends Stops with TableInfo<$StopsTable, Stop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPopularMeta = const VerificationMeta(
    'isPopular',
  );
  @override
  late final GeneratedColumn<bool> isPopular = GeneratedColumn<bool>(
    'is_popular',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_popular" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    latitude,
    longitude,
    isPopular,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stops';
  @override
  VerificationContext validateIntegrity(
    Insertable<Stop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('is_popular')) {
      context.handle(
        _isPopularMeta,
        isPopular.isAcceptableOrUnknown(data['is_popular']!, _isPopularMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Stop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Stop(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      isPopular: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_popular'],
      )!,
    );
  }

  @override
  $StopsTable createAlias(String alias) {
    return $StopsTable(attachedDatabase, alias);
  }
}

class Stop extends DataClass implements Insertable<Stop> {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final bool isPopular;
  const Stop({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.isPopular,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['is_popular'] = Variable<bool>(isPopular);
    return map;
  }

  StopsCompanion toCompanion(bool nullToAbsent) {
    return StopsCompanion(
      id: Value(id),
      name: Value(name),
      latitude: Value(latitude),
      longitude: Value(longitude),
      isPopular: Value(isPopular),
    );
  }

  factory Stop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Stop(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      isPopular: serializer.fromJson<bool>(json['isPopular']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'isPopular': serializer.toJson<bool>(isPopular),
    };
  }

  Stop copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    bool? isPopular,
  }) => Stop(
    id: id ?? this.id,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    isPopular: isPopular ?? this.isPopular,
  );
  Stop copyWithCompanion(StopsCompanion data) {
    return Stop(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      isPopular: data.isPopular.present ? data.isPopular.value : this.isPopular,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Stop(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('isPopular: $isPopular')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, latitude, longitude, isPopular);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Stop &&
          other.id == this.id &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.isPopular == this.isPopular);
}

class StopsCompanion extends UpdateCompanion<Stop> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<bool> isPopular;
  final Value<int> rowid;
  const StopsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.isPopular = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StopsCompanion.insert({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    this.isPopular = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       latitude = Value(latitude),
       longitude = Value(longitude);
  static Insertable<Stop> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<bool>? isPopular,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (isPopular != null) 'is_popular': isPopular,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StopsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<bool>? isPopular,
    Value<int>? rowid,
  }) {
    return StopsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isPopular: isPopular ?? this.isPopular,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (isPopular.present) {
      map['is_popular'] = Variable<bool>(isPopular.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StopsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('isPopular: $isPopular, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BusRoutesTable extends BusRoutes
    with TableInfo<$BusRoutesTable, BusRoute> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusRoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, type];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bus_routes';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusRoute> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BusRoute map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusRoute(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
    );
  }

  @override
  $BusRoutesTable createAlias(String alias) {
    return $BusRoutesTable(attachedDatabase, alias);
  }
}

class BusRoute extends DataClass implements Insertable<BusRoute> {
  final String id;
  final String name;
  final String type;
  const BusRoute({required this.id, required this.name, required this.type});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    return map;
  }

  BusRoutesCompanion toCompanion(bool nullToAbsent) {
    return BusRoutesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
    );
  }

  factory BusRoute.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusRoute(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
    };
  }

  BusRoute copyWith({String? id, String? name, String? type}) => BusRoute(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
  );
  BusRoute copyWithCompanion(BusRoutesCompanion data) {
    return BusRoute(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusRoute(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusRoute &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type);
}

class BusRoutesCompanion extends UpdateCompanion<BusRoute> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<int> rowid;
  const BusRoutesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusRoutesCompanion.insert({
    required String id,
    required String name,
    required String type,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type);
  static Insertable<BusRoute> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusRoutesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<int>? rowid,
  }) {
    return BusRoutesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusRoutesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RouteStopsTable extends RouteStops
    with TableInfo<$RouteStopsTable, RouteStop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RouteStopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bus_routes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stops (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [routeId, stopId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'route_stops';
  @override
  VerificationContext validateIntegrity(
    Insertable<RouteStop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stopIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routeId, stopId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {routeId, position},
  ];
  @override
  RouteStop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RouteStop(
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $RouteStopsTable createAlias(String alias) {
    return $RouteStopsTable(attachedDatabase, alias);
  }
}

class RouteStop extends DataClass implements Insertable<RouteStop> {
  final String routeId;
  final String stopId;
  final int position;
  const RouteStop({
    required this.routeId,
    required this.stopId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['route_id'] = Variable<String>(routeId);
    map['stop_id'] = Variable<String>(stopId);
    map['position'] = Variable<int>(position);
    return map;
  }

  RouteStopsCompanion toCompanion(bool nullToAbsent) {
    return RouteStopsCompanion(
      routeId: Value(routeId),
      stopId: Value(stopId),
      position: Value(position),
    );
  }

  factory RouteStop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RouteStop(
      routeId: serializer.fromJson<String>(json['routeId']),
      stopId: serializer.fromJson<String>(json['stopId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routeId': serializer.toJson<String>(routeId),
      'stopId': serializer.toJson<String>(stopId),
      'position': serializer.toJson<int>(position),
    };
  }

  RouteStop copyWith({String? routeId, String? stopId, int? position}) =>
      RouteStop(
        routeId: routeId ?? this.routeId,
        stopId: stopId ?? this.stopId,
        position: position ?? this.position,
      );
  RouteStop copyWithCompanion(RouteStopsCompanion data) {
    return RouteStop(
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RouteStop(')
          ..write('routeId: $routeId, ')
          ..write('stopId: $stopId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(routeId, stopId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RouteStop &&
          other.routeId == this.routeId &&
          other.stopId == this.stopId &&
          other.position == this.position);
}

class RouteStopsCompanion extends UpdateCompanion<RouteStop> {
  final Value<String> routeId;
  final Value<String> stopId;
  final Value<int> position;
  final Value<int> rowid;
  const RouteStopsCompanion({
    this.routeId = const Value.absent(),
    this.stopId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RouteStopsCompanion.insert({
    required String routeId,
    required String stopId,
    required int position,
    this.rowid = const Value.absent(),
  }) : routeId = Value(routeId),
       stopId = Value(stopId),
       position = Value(position);
  static Insertable<RouteStop> custom({
    Expression<String>? routeId,
    Expression<String>? stopId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routeId != null) 'route_id': routeId,
      if (stopId != null) 'stop_id': stopId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RouteStopsCompanion copyWith({
    Value<String>? routeId,
    Value<String>? stopId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return RouteStopsCompanion(
      routeId: routeId ?? this.routeId,
      stopId: stopId ?? this.stopId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RouteStopsCompanion(')
          ..write('routeId: $routeId, ')
          ..write('stopId: $stopId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FaresTable extends Fares with TableInfo<$FaresTable, Fare> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FaresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bus_routes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fromStopIdMeta = const VerificationMeta(
    'fromStopId',
  );
  @override
  late final GeneratedColumn<String> fromStopId = GeneratedColumn<String>(
    'from_stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stops (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _toStopIdMeta = const VerificationMeta(
    'toStopId',
  );
  @override
  late final GeneratedColumn<String> toStopId = GeneratedColumn<String>(
    'to_stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stops (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _amountEtbMeta = const VerificationMeta(
    'amountEtb',
  );
  @override
  late final GeneratedColumn<double> amountEtb = GeneratedColumn<double>(
    'amount_etb',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedOnMeta = const VerificationMeta(
    'checkedOn',
  );
  @override
  late final GeneratedColumn<DateTime> checkedOn = GeneratedColumn<DateTime>(
    'checked_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    routeId,
    fromStopId,
    toStopId,
    amountEtb,
    checkedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fares';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fare> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('from_stop_id')) {
      context.handle(
        _fromStopIdMeta,
        fromStopId.isAcceptableOrUnknown(
          data['from_stop_id']!,
          _fromStopIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromStopIdMeta);
    }
    if (data.containsKey('to_stop_id')) {
      context.handle(
        _toStopIdMeta,
        toStopId.isAcceptableOrUnknown(data['to_stop_id']!, _toStopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toStopIdMeta);
    }
    if (data.containsKey('amount_etb')) {
      context.handle(
        _amountEtbMeta,
        amountEtb.isAcceptableOrUnknown(data['amount_etb']!, _amountEtbMeta),
      );
    } else if (isInserting) {
      context.missing(_amountEtbMeta);
    }
    if (data.containsKey('checked_on')) {
      context.handle(
        _checkedOnMeta,
        checkedOn.isAcceptableOrUnknown(data['checked_on']!, _checkedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routeId, fromStopId, toStopId};
  @override
  Fare map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fare(
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      fromStopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_stop_id'],
      )!,
      toStopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_stop_id'],
      )!,
      amountEtb: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount_etb'],
      )!,
      checkedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_on'],
      )!,
    );
  }

  @override
  $FaresTable createAlias(String alias) {
    return $FaresTable(attachedDatabase, alias);
  }
}

class Fare extends DataClass implements Insertable<Fare> {
  final String routeId;
  final String fromStopId;
  final String toStopId;
  final double amountEtb;
  final DateTime checkedOn;
  const Fare({
    required this.routeId,
    required this.fromStopId,
    required this.toStopId,
    required this.amountEtb,
    required this.checkedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['route_id'] = Variable<String>(routeId);
    map['from_stop_id'] = Variable<String>(fromStopId);
    map['to_stop_id'] = Variable<String>(toStopId);
    map['amount_etb'] = Variable<double>(amountEtb);
    map['checked_on'] = Variable<DateTime>(checkedOn);
    return map;
  }

  FaresCompanion toCompanion(bool nullToAbsent) {
    return FaresCompanion(
      routeId: Value(routeId),
      fromStopId: Value(fromStopId),
      toStopId: Value(toStopId),
      amountEtb: Value(amountEtb),
      checkedOn: Value(checkedOn),
    );
  }

  factory Fare.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fare(
      routeId: serializer.fromJson<String>(json['routeId']),
      fromStopId: serializer.fromJson<String>(json['fromStopId']),
      toStopId: serializer.fromJson<String>(json['toStopId']),
      amountEtb: serializer.fromJson<double>(json['amountEtb']),
      checkedOn: serializer.fromJson<DateTime>(json['checkedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routeId': serializer.toJson<String>(routeId),
      'fromStopId': serializer.toJson<String>(fromStopId),
      'toStopId': serializer.toJson<String>(toStopId),
      'amountEtb': serializer.toJson<double>(amountEtb),
      'checkedOn': serializer.toJson<DateTime>(checkedOn),
    };
  }

  Fare copyWith({
    String? routeId,
    String? fromStopId,
    String? toStopId,
    double? amountEtb,
    DateTime? checkedOn,
  }) => Fare(
    routeId: routeId ?? this.routeId,
    fromStopId: fromStopId ?? this.fromStopId,
    toStopId: toStopId ?? this.toStopId,
    amountEtb: amountEtb ?? this.amountEtb,
    checkedOn: checkedOn ?? this.checkedOn,
  );
  Fare copyWithCompanion(FaresCompanion data) {
    return Fare(
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      fromStopId: data.fromStopId.present
          ? data.fromStopId.value
          : this.fromStopId,
      toStopId: data.toStopId.present ? data.toStopId.value : this.toStopId,
      amountEtb: data.amountEtb.present ? data.amountEtb.value : this.amountEtb,
      checkedOn: data.checkedOn.present ? data.checkedOn.value : this.checkedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fare(')
          ..write('routeId: $routeId, ')
          ..write('fromStopId: $fromStopId, ')
          ..write('toStopId: $toStopId, ')
          ..write('amountEtb: $amountEtb, ')
          ..write('checkedOn: $checkedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(routeId, fromStopId, toStopId, amountEtb, checkedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fare &&
          other.routeId == this.routeId &&
          other.fromStopId == this.fromStopId &&
          other.toStopId == this.toStopId &&
          other.amountEtb == this.amountEtb &&
          other.checkedOn == this.checkedOn);
}

class FaresCompanion extends UpdateCompanion<Fare> {
  final Value<String> routeId;
  final Value<String> fromStopId;
  final Value<String> toStopId;
  final Value<double> amountEtb;
  final Value<DateTime> checkedOn;
  final Value<int> rowid;
  const FaresCompanion({
    this.routeId = const Value.absent(),
    this.fromStopId = const Value.absent(),
    this.toStopId = const Value.absent(),
    this.amountEtb = const Value.absent(),
    this.checkedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FaresCompanion.insert({
    required String routeId,
    required String fromStopId,
    required String toStopId,
    required double amountEtb,
    required DateTime checkedOn,
    this.rowid = const Value.absent(),
  }) : routeId = Value(routeId),
       fromStopId = Value(fromStopId),
       toStopId = Value(toStopId),
       amountEtb = Value(amountEtb),
       checkedOn = Value(checkedOn);
  static Insertable<Fare> custom({
    Expression<String>? routeId,
    Expression<String>? fromStopId,
    Expression<String>? toStopId,
    Expression<double>? amountEtb,
    Expression<DateTime>? checkedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routeId != null) 'route_id': routeId,
      if (fromStopId != null) 'from_stop_id': fromStopId,
      if (toStopId != null) 'to_stop_id': toStopId,
      if (amountEtb != null) 'amount_etb': amountEtb,
      if (checkedOn != null) 'checked_on': checkedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FaresCompanion copyWith({
    Value<String>? routeId,
    Value<String>? fromStopId,
    Value<String>? toStopId,
    Value<double>? amountEtb,
    Value<DateTime>? checkedOn,
    Value<int>? rowid,
  }) {
    return FaresCompanion(
      routeId: routeId ?? this.routeId,
      fromStopId: fromStopId ?? this.fromStopId,
      toStopId: toStopId ?? this.toStopId,
      amountEtb: amountEtb ?? this.amountEtb,
      checkedOn: checkedOn ?? this.checkedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (fromStopId.present) {
      map['from_stop_id'] = Variable<String>(fromStopId.value);
    }
    if (toStopId.present) {
      map['to_stop_id'] = Variable<String>(toStopId.value);
    }
    if (amountEtb.present) {
      map['amount_etb'] = Variable<double>(amountEtb.value);
    }
    if (checkedOn.present) {
      map['checked_on'] = Variable<DateTime>(checkedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FaresCompanion(')
          ..write('routeId: $routeId, ')
          ..write('fromStopId: $fromStopId, ')
          ..write('toStopId: $toStopId, ')
          ..write('amountEtb: $amountEtb, ')
          ..write('checkedOn: $checkedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RouteShapePointsTable extends RouteShapePoints
    with TableInfo<$RouteShapePointsTable, RouteShapePoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RouteShapePointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bus_routes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    position,
    latitude,
    longitude,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'route_shape_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<RouteShapePoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {routeId, position},
  ];
  @override
  RouteShapePoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RouteShapePoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
    );
  }

  @override
  $RouteShapePointsTable createAlias(String alias) {
    return $RouteShapePointsTable(attachedDatabase, alias);
  }
}

class RouteShapePoint extends DataClass implements Insertable<RouteShapePoint> {
  final int id;
  final String routeId;
  final int position;
  final double latitude;
  final double longitude;
  const RouteShapePoint({
    required this.id,
    required this.routeId,
    required this.position,
    required this.latitude,
    required this.longitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['route_id'] = Variable<String>(routeId);
    map['position'] = Variable<int>(position);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    return map;
  }

  RouteShapePointsCompanion toCompanion(bool nullToAbsent) {
    return RouteShapePointsCompanion(
      id: Value(id),
      routeId: Value(routeId),
      position: Value(position),
      latitude: Value(latitude),
      longitude: Value(longitude),
    );
  }

  factory RouteShapePoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RouteShapePoint(
      id: serializer.fromJson<int>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      position: serializer.fromJson<int>(json['position']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routeId': serializer.toJson<String>(routeId),
      'position': serializer.toJson<int>(position),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
    };
  }

  RouteShapePoint copyWith({
    int? id,
    String? routeId,
    int? position,
    double? latitude,
    double? longitude,
  }) => RouteShapePoint(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    position: position ?? this.position,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
  );
  RouteShapePoint copyWithCompanion(RouteShapePointsCompanion data) {
    return RouteShapePoint(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      position: data.position.present ? data.position.value : this.position,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RouteShapePoint(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('position: $position, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routeId, position, latitude, longitude);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RouteShapePoint &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.position == this.position &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude);
}

class RouteShapePointsCompanion extends UpdateCompanion<RouteShapePoint> {
  final Value<int> id;
  final Value<String> routeId;
  final Value<int> position;
  final Value<double> latitude;
  final Value<double> longitude;
  const RouteShapePointsCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.position = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
  });
  RouteShapePointsCompanion.insert({
    this.id = const Value.absent(),
    required String routeId,
    required int position,
    required double latitude,
    required double longitude,
  }) : routeId = Value(routeId),
       position = Value(position),
       latitude = Value(latitude),
       longitude = Value(longitude);
  static Insertable<RouteShapePoint> custom({
    Expression<int>? id,
    Expression<String>? routeId,
    Expression<int>? position,
    Expression<double>? latitude,
    Expression<double>? longitude,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (position != null) 'position': position,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    });
  }

  RouteShapePointsCompanion copyWith({
    Value<int>? id,
    Value<String>? routeId,
    Value<int>? position,
    Value<double>? latitude,
    Value<double>? longitude,
  }) {
    return RouteShapePointsCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      position: position ?? this.position,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RouteShapePointsCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('position: $position, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StopsTable stops = $StopsTable(this);
  late final $BusRoutesTable busRoutes = $BusRoutesTable(this);
  late final $RouteStopsTable routeStops = $RouteStopsTable(this);
  late final $FaresTable fares = $FaresTable(this);
  late final $RouteShapePointsTable routeShapePoints = $RouteShapePointsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stops,
    busRoutes,
    routeStops,
    fares,
    routeShapePoints,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bus_routes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('route_stops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bus_routes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fares', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bus_routes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('route_shape_points', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$StopsTableCreateCompanionBuilder = StopsCompanion Function({
  required String id,
  required String name,
  required double latitude,
  required double longitude,
  Value<bool> isPopular,
  Value<int> rowid,
});
typedef $$StopsTableUpdateCompanionBuilder = StopsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<double> latitude,
  Value<double> longitude,
  Value<bool> isPopular,
  Value<int> rowid,
});

final class $$StopsTableReferences
    extends BaseReferences<_$AppDatabase, $StopsTable, Stop> {
  $$StopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RouteStopsTable, List<RouteStop>>
  _routeStopsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routeStops,
    aliasName: 'stops__id__route_stops__stop_id',
  );

  $$RouteStopsTableProcessedTableManager get routeStopsRefs {
    final manager = $$RouteStopsTableTableManager(
      $_db,
      $_db.routeStops,
    ).filter((f) => f.stopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_routeStopsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FaresTable, List<Fare>> _faresFromStopTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.fares,
    aliasName: 'stops__id__fares__from_stop_id',
  );

  $$FaresTableProcessedTableManager get faresFromStop {
    final manager = $$FaresTableTableManager(
      $_db,
      $_db.fares,
    ).filter((f) => f.fromStopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_faresFromStopTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FaresTable, List<Fare>> _faresToStopTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.fares,
    aliasName: 'stops__id__fares__to_stop_id',
  );

  $$FaresTableProcessedTableManager get faresToStop {
    final manager = $$FaresTableTableManager(
      $_db,
      $_db.fares,
    ).filter((f) => f.toStopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_faresToStopTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StopsTableFilterComposer extends Composer<_$AppDatabase, $StopsTable> {
  $$StopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPopular => $composableBuilder(
    column: $table.isPopular,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routeStopsRefs(
    Expression<bool> Function($$RouteStopsTableFilterComposer f) f,
  ) {
    final $$RouteStopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routeStops,
      getReferencedColumn: (t) => t.stopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RouteStopsTableFilterComposer(
            $db: $db,
            $table: $db.routeStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> faresFromStop(
    Expression<bool> Function($$FaresTableFilterComposer f) f,
  ) {
    final $$FaresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fares,
      getReferencedColumn: (t) => t.fromStopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaresTableFilterComposer(
            $db: $db,
            $table: $db.fares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> faresToStop(
    Expression<bool> Function($$FaresTableFilterComposer f) f,
  ) {
    final $$FaresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fares,
      getReferencedColumn: (t) => t.toStopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaresTableFilterComposer(
            $db: $db,
            $table: $db.fares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StopsTableOrderingComposer
    extends Composer<_$AppDatabase, $StopsTable> {
  $$StopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPopular => $composableBuilder(
    column: $table.isPopular,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StopsTable> {
  $$StopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<bool> get isPopular =>
      $composableBuilder(column: $table.isPopular, builder: (column) => column);

  Expression<T> routeStopsRefs<T extends Object>(
    Expression<T> Function($$RouteStopsTableAnnotationComposer a) f,
  ) {
    final $$RouteStopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routeStops,
      getReferencedColumn: (t) => t.stopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RouteStopsTableAnnotationComposer(
            $db: $db,
            $table: $db.routeStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> faresFromStop<T extends Object>(
    Expression<T> Function($$FaresTableAnnotationComposer a) f,
  ) {
    final $$FaresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fares,
      getReferencedColumn: (t) => t.fromStopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaresTableAnnotationComposer(
            $db: $db,
            $table: $db.fares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> faresToStop<T extends Object>(
    Expression<T> Function($$FaresTableAnnotationComposer a) f,
  ) {
    final $$FaresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fares,
      getReferencedColumn: (t) => t.toStopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaresTableAnnotationComposer(
            $db: $db,
            $table: $db.fares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StopsTable,
          Stop,
          $$StopsTableFilterComposer,
          $$StopsTableOrderingComposer,
          $$StopsTableAnnotationComposer,
          $$StopsTableCreateCompanionBuilder,
          $$StopsTableUpdateCompanionBuilder,
          (Stop, $$StopsTableReferences),
          Stop,
          PrefetchHooks Function({
            bool routeStopsRefs,
            bool faresFromStop,
            bool faresToStop,
          })
        > {
  $$StopsTableTableManager(_$AppDatabase db, $StopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<bool> isPopular = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopsCompanion(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                isPopular: isPopular,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double latitude,
                required double longitude,
                Value<bool> isPopular = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopsCompanion.insert(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                isPopular: isPopular,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StopsTable, Stop>(table),
                  $$StopsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routeStopsRefs = false,
                faresFromStop = false,
                faresToStop = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routeStopsRefs) db.routeStops,
                    if (faresFromStop) db.fares,
                    if (faresToStop) db.fares,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routeStopsRefs)
                        await $_getPrefetchedDataByColumns<
                          Stop,
                          $StopsTable,
                          RouteStop,
                          $RouteStopsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StopsTableReferences
                              ._routeStopsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StopsTableReferences(
                                db,
                                table,
                                p0,
                              ).routeStopsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'stop_id',
                          typedResults: items,
                        ),
                      if (faresFromStop)
                        await $_getPrefetchedDataByColumns<
                          Stop,
                          $StopsTable,
                          Fare,
                          $FaresTable
                        >(
                          currentTable: table,
                          referencedTable: $$StopsTableReferences
                              ._faresFromStopTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StopsTableReferences(
                                db,
                                table,
                                p0,
                              ).faresFromStop,
                          currentColumn: 'id',
                          referencedColumn: 'from_stop_id',
                          typedResults: items,
                        ),
                      if (faresToStop)
                        await $_getPrefetchedDataByColumns<
                          Stop,
                          $StopsTable,
                          Fare,
                          $FaresTable
                        >(
                          currentTable: table,
                          referencedTable: $$StopsTableReferences
                              ._faresToStopTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StopsTableReferences(db, table, p0).faresToStop,
                          currentColumn: 'id',
                          referencedColumn: 'to_stop_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StopsTable,
      Stop,
      $$StopsTableFilterComposer,
      $$StopsTableOrderingComposer,
      $$StopsTableAnnotationComposer,
      $$StopsTableCreateCompanionBuilder,
      $$StopsTableUpdateCompanionBuilder,
      (Stop, $$StopsTableReferences),
      Stop,
      PrefetchHooks Function({
        bool routeStopsRefs,
        bool faresFromStop,
        bool faresToStop,
      })
    >;
typedef $$BusRoutesTableCreateCompanionBuilder = BusRoutesCompanion Function({
  required String id,
  required String name,
  required String type,
  Value<int> rowid,
});
typedef $$BusRoutesTableUpdateCompanionBuilder = BusRoutesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> type,
  Value<int> rowid,
});

final class $$BusRoutesTableReferences
    extends BaseReferences<_$AppDatabase, $BusRoutesTable, BusRoute> {
  $$BusRoutesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RouteStopsTable, List<RouteStop>>
  _routeStopsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routeStops,
    aliasName: 'bus_routes__id__route_stops__route_id',
  );

  $$RouteStopsTableProcessedTableManager get routeStopsRefs {
    final manager = $$RouteStopsTableTableManager(
      $_db,
      $_db.routeStops,
    ).filter((f) => f.routeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_routeStopsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FaresTable, List<Fare>> _faresRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.fares,
    aliasName: 'bus_routes__id__fares__route_id',
  );

  $$FaresTableProcessedTableManager get faresRefs {
    final manager = $$FaresTableTableManager(
      $_db,
      $_db.fares,
    ).filter((f) => f.routeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_faresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RouteShapePointsTable, List<RouteShapePoint>>
  _routeShapePointsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routeShapePoints,
    aliasName: 'bus_routes__id__route_shape_points__route_id',
  );

  $$RouteShapePointsTableProcessedTableManager get routeShapePointsRefs {
    final manager = $$RouteShapePointsTableTableManager(
      $_db,
      $_db.routeShapePoints,
    ).filter((f) => f.routeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routeShapePointsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BusRoutesTableFilterComposer
    extends Composer<_$AppDatabase, $BusRoutesTable> {
  $$BusRoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> routeStopsRefs(
    Expression<bool> Function($$RouteStopsTableFilterComposer f) f,
  ) {
    final $$RouteStopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routeStops,
      getReferencedColumn: (t) => t.routeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RouteStopsTableFilterComposer(
            $db: $db,
            $table: $db.routeStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> faresRefs(
    Expression<bool> Function($$FaresTableFilterComposer f) f,
  ) {
    final $$FaresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fares,
      getReferencedColumn: (t) => t.routeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaresTableFilterComposer(
            $db: $db,
            $table: $db.fares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> routeShapePointsRefs(
    Expression<bool> Function($$RouteShapePointsTableFilterComposer f) f,
  ) {
    final $$RouteShapePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routeShapePoints,
      getReferencedColumn: (t) => t.routeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RouteShapePointsTableFilterComposer(
            $db: $db,
            $table: $db.routeShapePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BusRoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $BusRoutesTable> {
  $$BusRoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BusRoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusRoutesTable> {
  $$BusRoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  Expression<T> routeStopsRefs<T extends Object>(
    Expression<T> Function($$RouteStopsTableAnnotationComposer a) f,
  ) {
    final $$RouteStopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routeStops,
      getReferencedColumn: (t) => t.routeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RouteStopsTableAnnotationComposer(
            $db: $db,
            $table: $db.routeStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> faresRefs<T extends Object>(
    Expression<T> Function($$FaresTableAnnotationComposer a) f,
  ) {
    final $$FaresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fares,
      getReferencedColumn: (t) => t.routeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FaresTableAnnotationComposer(
            $db: $db,
            $table: $db.fares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> routeShapePointsRefs<T extends Object>(
    Expression<T> Function($$RouteShapePointsTableAnnotationComposer a) f,
  ) {
    final $$RouteShapePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routeShapePoints,
      getReferencedColumn: (t) => t.routeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RouteShapePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.routeShapePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BusRoutesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BusRoutesTable,
          BusRoute,
          $$BusRoutesTableFilterComposer,
          $$BusRoutesTableOrderingComposer,
          $$BusRoutesTableAnnotationComposer,
          $$BusRoutesTableCreateCompanionBuilder,
          $$BusRoutesTableUpdateCompanionBuilder,
          (BusRoute, $$BusRoutesTableReferences),
          BusRoute,
          PrefetchHooks Function({
            bool routeStopsRefs,
            bool faresRefs,
            bool routeShapePointsRefs,
          })
        > {
  $$BusRoutesTableTableManager(_$AppDatabase db, $BusRoutesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusRoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BusRoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusRoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BusRoutesCompanion(
                id: id,
                name: name,
                type: type,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String type,
                Value<int> rowid = const Value.absent(),
              }) => BusRoutesCompanion.insert(
                id: id,
                name: name,
                type: type,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BusRoutesTable, BusRoute>(table),
                  $$BusRoutesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routeStopsRefs = false,
                faresRefs = false,
                routeShapePointsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routeStopsRefs) db.routeStops,
                    if (faresRefs) db.fares,
                    if (routeShapePointsRefs) db.routeShapePoints,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routeStopsRefs)
                        await $_getPrefetchedDataByColumns<
                          BusRoute,
                          $BusRoutesTable,
                          RouteStop,
                          $RouteStopsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BusRoutesTableReferences
                              ._routeStopsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BusRoutesTableReferences(
                                db,
                                table,
                                p0,
                              ).routeStopsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'route_id',
                          typedResults: items,
                        ),
                      if (faresRefs)
                        await $_getPrefetchedDataByColumns<
                          BusRoute,
                          $BusRoutesTable,
                          Fare,
                          $FaresTable
                        >(
                          currentTable: table,
                          referencedTable: $$BusRoutesTableReferences
                              ._faresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BusRoutesTableReferences(
                                db,
                                table,
                                p0,
                              ).faresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'route_id',
                          typedResults: items,
                        ),
                      if (routeShapePointsRefs)
                        await $_getPrefetchedDataByColumns<
                          BusRoute,
                          $BusRoutesTable,
                          RouteShapePoint,
                          $RouteShapePointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BusRoutesTableReferences
                              ._routeShapePointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BusRoutesTableReferences(
                                db,
                                table,
                                p0,
                              ).routeShapePointsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'route_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BusRoutesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BusRoutesTable,
      BusRoute,
      $$BusRoutesTableFilterComposer,
      $$BusRoutesTableOrderingComposer,
      $$BusRoutesTableAnnotationComposer,
      $$BusRoutesTableCreateCompanionBuilder,
      $$BusRoutesTableUpdateCompanionBuilder,
      (BusRoute, $$BusRoutesTableReferences),
      BusRoute,
      PrefetchHooks Function({
        bool routeStopsRefs,
        bool faresRefs,
        bool routeShapePointsRefs,
      })
    >;
typedef $$RouteStopsTableCreateCompanionBuilder = RouteStopsCompanion Function({
  required String routeId,
  required String stopId,
  required int position,
  Value<int> rowid,
});
typedef $$RouteStopsTableUpdateCompanionBuilder = RouteStopsCompanion Function({
  Value<String> routeId,
  Value<String> stopId,
  Value<int> position,
  Value<int> rowid,
});

final class $$RouteStopsTableReferences
    extends BaseReferences<_$AppDatabase, $RouteStopsTable, RouteStop> {
  $$RouteStopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BusRoutesTable _routeIdTable(_$AppDatabase db) =>
      db.busRoutes.createAlias('route_stops__route_id__bus_routes__id');

  $$BusRoutesTableProcessedTableManager get routeId {
    final $_column = $_itemColumn<String>('route_id')!;

    final manager = $$BusRoutesTableTableManager(
      $_db,
      $_db.busRoutes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StopsTable _stopIdTable(_$AppDatabase db) =>
      db.stops.createAlias('route_stops__stop_id__stops__id');

  $$StopsTableProcessedTableManager get stopId {
    final $_column = $_itemColumn<String>('stop_id')!;

    final manager = $$StopsTableTableManager(
      $_db,
      $_db.stops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_stopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RouteStopsTableFilterComposer
    extends Composer<_$AppDatabase, $RouteStopsTable> {
  $$RouteStopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$BusRoutesTableFilterComposer get routeId {
    final $$BusRoutesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableFilterComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableFilterComposer get stopId {
    final $$StopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableFilterComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RouteStopsTableOrderingComposer
    extends Composer<_$AppDatabase, $RouteStopsTable> {
  $$RouteStopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$BusRoutesTableOrderingComposer get routeId {
    final $$BusRoutesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableOrderingComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableOrderingComposer get stopId {
    final $$StopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableOrderingComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RouteStopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RouteStopsTable> {
  $$RouteStopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$BusRoutesTableAnnotationComposer get routeId {
    final $$BusRoutesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableAnnotationComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableAnnotationComposer get stopId {
    final $$StopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableAnnotationComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RouteStopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RouteStopsTable,
          RouteStop,
          $$RouteStopsTableFilterComposer,
          $$RouteStopsTableOrderingComposer,
          $$RouteStopsTableAnnotationComposer,
          $$RouteStopsTableCreateCompanionBuilder,
          $$RouteStopsTableUpdateCompanionBuilder,
          (RouteStop, $$RouteStopsTableReferences),
          RouteStop,
          PrefetchHooks Function({bool routeId, bool stopId})
        > {
  $$RouteStopsTableTableManager(_$AppDatabase db, $RouteStopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RouteStopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RouteStopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RouteStopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> routeId = const Value.absent(),
                Value<String> stopId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RouteStopsCompanion(
                routeId: routeId,
                stopId: stopId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String routeId,
                required String stopId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => RouteStopsCompanion.insert(
                routeId: routeId,
                stopId: stopId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RouteStopsTable, RouteStop>(table),
                  $$RouteStopsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routeId = false, stopId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routeId,
                        referencedTable: $$RouteStopsTableReferences
                            ._routeIdTable(db),
                        referencedColumn: $$RouteStopsTableReferences
                            ._routeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (stopId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.stopId,
                        referencedTable: $$RouteStopsTableReferences
                            ._stopIdTable(db),
                        referencedColumn: $$RouteStopsTableReferences
                            ._stopIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RouteStopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RouteStopsTable,
      RouteStop,
      $$RouteStopsTableFilterComposer,
      $$RouteStopsTableOrderingComposer,
      $$RouteStopsTableAnnotationComposer,
      $$RouteStopsTableCreateCompanionBuilder,
      $$RouteStopsTableUpdateCompanionBuilder,
      (RouteStop, $$RouteStopsTableReferences),
      RouteStop,
      PrefetchHooks Function({bool routeId, bool stopId})
    >;
typedef $$FaresTableCreateCompanionBuilder = FaresCompanion Function({
  required String routeId,
  required String fromStopId,
  required String toStopId,
  required double amountEtb,
  required DateTime checkedOn,
  Value<int> rowid,
});
typedef $$FaresTableUpdateCompanionBuilder = FaresCompanion Function({
  Value<String> routeId,
  Value<String> fromStopId,
  Value<String> toStopId,
  Value<double> amountEtb,
  Value<DateTime> checkedOn,
  Value<int> rowid,
});

final class $$FaresTableReferences
    extends BaseReferences<_$AppDatabase, $FaresTable, Fare> {
  $$FaresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BusRoutesTable _routeIdTable(_$AppDatabase db) =>
      db.busRoutes.createAlias('fares__route_id__bus_routes__id');

  $$BusRoutesTableProcessedTableManager get routeId {
    final $_column = $_itemColumn<String>('route_id')!;

    final manager = $$BusRoutesTableTableManager(
      $_db,
      $_db.busRoutes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StopsTable _fromStopIdTable(_$AppDatabase db) =>
      db.stops.createAlias('fares__from_stop_id__stops__id');

  $$StopsTableProcessedTableManager get fromStopId {
    final $_column = $_itemColumn<String>('from_stop_id')!;

    final manager = $$StopsTableTableManager(
      $_db,
      $_db.stops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromStopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StopsTable _toStopIdTable(_$AppDatabase db) =>
      db.stops.createAlias('fares__to_stop_id__stops__id');

  $$StopsTableProcessedTableManager get toStopId {
    final $_column = $_itemColumn<String>('to_stop_id')!;

    final manager = $$StopsTableTableManager(
      $_db,
      $_db.stops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toStopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FaresTableFilterComposer extends Composer<_$AppDatabase, $FaresTable> {
  $$FaresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get amountEtb => $composableBuilder(
    column: $table.amountEtb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedOn => $composableBuilder(
    column: $table.checkedOn,
    builder: (column) => ColumnFilters(column),
  );

  $$BusRoutesTableFilterComposer get routeId {
    final $$BusRoutesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableFilterComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableFilterComposer get fromStopId {
    final $$StopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromStopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableFilterComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableFilterComposer get toStopId {
    final $$StopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toStopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableFilterComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FaresTableOrderingComposer
    extends Composer<_$AppDatabase, $FaresTable> {
  $$FaresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get amountEtb => $composableBuilder(
    column: $table.amountEtb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedOn => $composableBuilder(
    column: $table.checkedOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$BusRoutesTableOrderingComposer get routeId {
    final $$BusRoutesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableOrderingComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableOrderingComposer get fromStopId {
    final $$StopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromStopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableOrderingComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableOrderingComposer get toStopId {
    final $$StopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toStopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableOrderingComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FaresTableAnnotationComposer
    extends Composer<_$AppDatabase, $FaresTable> {
  $$FaresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get amountEtb =>
      $composableBuilder(column: $table.amountEtb, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedOn =>
      $composableBuilder(column: $table.checkedOn, builder: (column) => column);

  $$BusRoutesTableAnnotationComposer get routeId {
    final $$BusRoutesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableAnnotationComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableAnnotationComposer get fromStopId {
    final $$StopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromStopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableAnnotationComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StopsTableAnnotationComposer get toStopId {
    final $$StopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toStopId,
      referencedTable: $db.stops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopsTableAnnotationComposer(
            $db: $db,
            $table: $db.stops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FaresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FaresTable,
          Fare,
          $$FaresTableFilterComposer,
          $$FaresTableOrderingComposer,
          $$FaresTableAnnotationComposer,
          $$FaresTableCreateCompanionBuilder,
          $$FaresTableUpdateCompanionBuilder,
          (Fare, $$FaresTableReferences),
          Fare,
          PrefetchHooks Function({bool routeId, bool fromStopId, bool toStopId})
        > {
  $$FaresTableTableManager(_$AppDatabase db, $FaresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FaresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FaresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FaresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> routeId = const Value.absent(),
                Value<String> fromStopId = const Value.absent(),
                Value<String> toStopId = const Value.absent(),
                Value<double> amountEtb = const Value.absent(),
                Value<DateTime> checkedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FaresCompanion(
                routeId: routeId,
                fromStopId: fromStopId,
                toStopId: toStopId,
                amountEtb: amountEtb,
                checkedOn: checkedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String routeId,
                required String fromStopId,
                required String toStopId,
                required double amountEtb,
                required DateTime checkedOn,
                Value<int> rowid = const Value.absent(),
              }) => FaresCompanion.insert(
                routeId: routeId,
                fromStopId: fromStopId,
                toStopId: toStopId,
                amountEtb: amountEtb,
                checkedOn: checkedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FaresTable, Fare>(table),
                  $$FaresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({routeId = false, fromStopId = false, toStopId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (routeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.routeId,
                            referencedTable: $$FaresTableReferences
                                ._routeIdTable(db),
                            referencedColumn: $$FaresTableReferences
                                ._routeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (fromStopId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fromStopId,
                            referencedTable: $$FaresTableReferences
                                ._fromStopIdTable(db),
                            referencedColumn: $$FaresTableReferences
                                ._fromStopIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (toStopId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.toStopId,
                            referencedTable: $$FaresTableReferences
                                ._toStopIdTable(db),
                            referencedColumn: $$FaresTableReferences
                                ._toStopIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$FaresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FaresTable,
      Fare,
      $$FaresTableFilterComposer,
      $$FaresTableOrderingComposer,
      $$FaresTableAnnotationComposer,
      $$FaresTableCreateCompanionBuilder,
      $$FaresTableUpdateCompanionBuilder,
      (Fare, $$FaresTableReferences),
      Fare,
      PrefetchHooks Function({bool routeId, bool fromStopId, bool toStopId})
    >;
typedef $$RouteShapePointsTableCreateCompanionBuilder =
    RouteShapePointsCompanion Function({
      Value<int> id,
      required String routeId,
      required int position,
      required double latitude,
      required double longitude,
    });
typedef $$RouteShapePointsTableUpdateCompanionBuilder =
    RouteShapePointsCompanion Function({
      Value<int> id,
      Value<String> routeId,
      Value<int> position,
      Value<double> latitude,
      Value<double> longitude,
    });

final class $$RouteShapePointsTableReferences
    extends
        BaseReferences<_$AppDatabase, $RouteShapePointsTable, RouteShapePoint> {
  $$RouteShapePointsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BusRoutesTable _routeIdTable(_$AppDatabase db) =>
      db.busRoutes.createAlias('route_shape_points__route_id__bus_routes__id');

  $$BusRoutesTableProcessedTableManager get routeId {
    final $_column = $_itemColumn<String>('route_id')!;

    final manager = $$BusRoutesTableTableManager(
      $_db,
      $_db.busRoutes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RouteShapePointsTableFilterComposer
    extends Composer<_$AppDatabase, $RouteShapePointsTable> {
  $$RouteShapePointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  $$BusRoutesTableFilterComposer get routeId {
    final $$BusRoutesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableFilterComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RouteShapePointsTableOrderingComposer
    extends Composer<_$AppDatabase, $RouteShapePointsTable> {
  $$RouteShapePointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  $$BusRoutesTableOrderingComposer get routeId {
    final $$BusRoutesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableOrderingComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RouteShapePointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RouteShapePointsTable> {
  $$RouteShapePointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  $$BusRoutesTableAnnotationComposer get routeId {
    final $$BusRoutesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routeId,
      referencedTable: $db.busRoutes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BusRoutesTableAnnotationComposer(
            $db: $db,
            $table: $db.busRoutes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RouteShapePointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RouteShapePointsTable,
          RouteShapePoint,
          $$RouteShapePointsTableFilterComposer,
          $$RouteShapePointsTableOrderingComposer,
          $$RouteShapePointsTableAnnotationComposer,
          $$RouteShapePointsTableCreateCompanionBuilder,
          $$RouteShapePointsTableUpdateCompanionBuilder,
          (RouteShapePoint, $$RouteShapePointsTableReferences),
          RouteShapePoint,
          PrefetchHooks Function({bool routeId})
        > {
  $$RouteShapePointsTableTableManager(
    _$AppDatabase db,
    $RouteShapePointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RouteShapePointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RouteShapePointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RouteShapePointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
              }) => RouteShapePointsCompanion(
                id: id,
                routeId: routeId,
                position: position,
                latitude: latitude,
                longitude: longitude,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String routeId,
                required int position,
                required double latitude,
                required double longitude,
              }) => RouteShapePointsCompanion.insert(
                id: id,
                routeId: routeId,
                position: position,
                latitude: latitude,
                longitude: longitude,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RouteShapePointsTable, RouteShapePoint>(table),
                  $$RouteShapePointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routeId,
                        referencedTable: $$RouteShapePointsTableReferences
                            ._routeIdTable(db),
                        referencedColumn: $$RouteShapePointsTableReferences
                            ._routeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RouteShapePointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RouteShapePointsTable,
      RouteShapePoint,
      $$RouteShapePointsTableFilterComposer,
      $$RouteShapePointsTableOrderingComposer,
      $$RouteShapePointsTableAnnotationComposer,
      $$RouteShapePointsTableCreateCompanionBuilder,
      $$RouteShapePointsTableUpdateCompanionBuilder,
      (RouteShapePoint, $$RouteShapePointsTableReferences),
      RouteShapePoint,
      PrefetchHooks Function({bool routeId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StopsTableTableManager get stops =>
      $$StopsTableTableManager(_db, _db.stops);
  $$BusRoutesTableTableManager get busRoutes =>
      $$BusRoutesTableTableManager(_db, _db.busRoutes);
  $$RouteStopsTableTableManager get routeStops =>
      $$RouteStopsTableTableManager(_db, _db.routeStops);
  $$FaresTableTableManager get fares =>
      $$FaresTableTableManager(_db, _db.fares);
  $$RouteShapePointsTableTableManager get routeShapePoints =>
      $$RouteShapePointsTableTableManager(_db, _db.routeShapePoints);
}

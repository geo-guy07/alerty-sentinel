/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class HazardEvent
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  HazardEvent._({
    this.id,
    required this.externalId,
    required this.hazardType,
    required this.title,
    required this.place,
    required this.magnitude,
    required this.latitude,
    required this.longitude,
    this.depthKm,
    required this.occurredAt,
    required this.source,
    this.url,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory HazardEvent({
    int? id,
    required String externalId,
    required String hazardType,
    required String title,
    required String place,
    required double magnitude,
    required double latitude,
    required double longitude,
    double? depthKm,
    required DateTime occurredAt,
    required String source,
    String? url,
    DateTime? createdAt,
  }) = _HazardEventImpl;

  factory HazardEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return HazardEvent(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      hazardType: jsonSerialization['hazardType'] as String,
      title: jsonSerialization['title'] as String,
      place: jsonSerialization['place'] as String,
      magnitude: (jsonSerialization['magnitude'] as num).toDouble(),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      depthKm: (jsonSerialization['depthKm'] as num?)?.toDouble(),
      occurredAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['occurredAt'],
      ),
      source: jsonSerialization['source'] as String,
      url: jsonSerialization['url'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = HazardEventTable();

  static const db = HazardEventRepository._();

  @override
  int? id;

  String externalId;

  String hazardType;

  String title;

  String place;

  double magnitude;

  double latitude;

  double longitude;

  double? depthKm;

  DateTime occurredAt;

  String source;

  String? url;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [HazardEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  HazardEvent copyWith({
    int? id,
    String? externalId,
    String? hazardType,
    String? title,
    String? place,
    double? magnitude,
    double? latitude,
    double? longitude,
    double? depthKm,
    DateTime? occurredAt,
    String? source,
    String? url,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HazardEvent',
      if (id != null) 'id': id,
      'externalId': externalId,
      'hazardType': hazardType,
      'title': title,
      'place': place,
      'magnitude': magnitude,
      'latitude': latitude,
      'longitude': longitude,
      if (depthKm != null) 'depthKm': depthKm,
      'occurredAt': occurredAt.toJson(),
      'source': source,
      if (url != null) 'url': url,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HazardEvent',
      if (id != null) 'id': id,
      'externalId': externalId,
      'hazardType': hazardType,
      'title': title,
      'place': place,
      'magnitude': magnitude,
      'latitude': latitude,
      'longitude': longitude,
      if (depthKm != null) 'depthKm': depthKm,
      'occurredAt': occurredAt.toJson(),
      'source': source,
      if (url != null) 'url': url,
      'createdAt': createdAt.toJson(),
    };
  }

  static HazardEventInclude include() {
    return HazardEventInclude._();
  }

  static HazardEventIncludeList includeList({
    _is.WhereExpressionBuilder<HazardEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HazardEventTable>? orderBy,
    _is.OrderByListBuilder<HazardEventTable>? orderByList,
    HazardEventInclude? include,
  }) {
    return HazardEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HazardEvent.t),
      orderByList: orderByList?.call(HazardEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HazardEventImpl extends HazardEvent {
  _HazardEventImpl({
    int? id,
    required String externalId,
    required String hazardType,
    required String title,
    required String place,
    required double magnitude,
    required double latitude,
    required double longitude,
    double? depthKm,
    required DateTime occurredAt,
    required String source,
    String? url,
    DateTime? createdAt,
  }) : super._(
         id: id,
         externalId: externalId,
         hazardType: hazardType,
         title: title,
         place: place,
         magnitude: magnitude,
         latitude: latitude,
         longitude: longitude,
         depthKm: depthKm,
         occurredAt: occurredAt,
         source: source,
         url: url,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [HazardEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  HazardEvent copyWith({
    Object? id = _Undefined,
    String? externalId,
    String? hazardType,
    String? title,
    String? place,
    double? magnitude,
    double? latitude,
    double? longitude,
    Object? depthKm = _Undefined,
    DateTime? occurredAt,
    String? source,
    Object? url = _Undefined,
    DateTime? createdAt,
  }) {
    return HazardEvent(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      hazardType: hazardType ?? this.hazardType,
      title: title ?? this.title,
      place: place ?? this.place,
      magnitude: magnitude ?? this.magnitude,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      depthKm: depthKm is double? ? depthKm : this.depthKm,
      occurredAt: occurredAt ?? this.occurredAt,
      source: source ?? this.source,
      url: url is String? ? url : this.url,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class HazardEventUpdateTable extends _is.UpdateTable<HazardEventTable> {
  HazardEventUpdateTable(super.table);

  _is.ColumnValue<String, String> externalId(String value) => _is.ColumnValue(
    table.externalId,
    value,
  );

  _is.ColumnValue<String, String> hazardType(String value) => _is.ColumnValue(
    table.hazardType,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> place(String value) => _is.ColumnValue(
    table.place,
    value,
  );

  _is.ColumnValue<double, double> magnitude(double value) => _is.ColumnValue(
    table.magnitude,
    value,
  );

  _is.ColumnValue<double, double> latitude(double value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<double, double> depthKm(double? value) => _is.ColumnValue(
    table.depthKm,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> occurredAt(DateTime value) =>
      _is.ColumnValue(
        table.occurredAt,
        value,
      );

  _is.ColumnValue<String, String> source(String value) => _is.ColumnValue(
    table.source,
    value,
  );

  _is.ColumnValue<String, String> url(String? value) => _is.ColumnValue(
    table.url,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class HazardEventTable extends _is.Table<int?> {
  HazardEventTable({super.tableRelation}) : super(tableName: 'hazard_event') {
    updateTable = HazardEventUpdateTable(this);
    externalId = _is.ColumnString(
      'externalId',
      this,
    );
    hazardType = _is.ColumnString(
      'hazardType',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    place = _is.ColumnString(
      'place',
      this,
    );
    magnitude = _is.ColumnDouble(
      'magnitude',
      this,
    );
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    depthKm = _is.ColumnDouble(
      'depthKm',
      this,
    );
    occurredAt = _is.ColumnDateTime(
      'occurredAt',
      this,
    );
    source = _is.ColumnString(
      'source',
      this,
    );
    url = _is.ColumnString(
      'url',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final HazardEventUpdateTable updateTable;

  late final _is.ColumnString externalId;

  late final _is.ColumnString hazardType;

  late final _is.ColumnString title;

  late final _is.ColumnString place;

  late final _is.ColumnDouble magnitude;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnDouble depthKm;

  late final _is.ColumnDateTime occurredAt;

  late final _is.ColumnString source;

  late final _is.ColumnString url;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    externalId,
    hazardType,
    title,
    place,
    magnitude,
    latitude,
    longitude,
    depthKm,
    occurredAt,
    source,
    url,
    createdAt,
  ];
}

class HazardEventInclude extends _is.IncludeObject {
  HazardEventInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => HazardEvent.t;
}

class HazardEventIncludeList extends _is.IncludeList {
  HazardEventIncludeList._({
    _is.WhereExpressionBuilder<HazardEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HazardEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => HazardEvent.t;
}

class HazardEventRepository {
  const HazardEventRepository._();

  /// Returns a list of [HazardEvent]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<HazardEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HazardEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HazardEventTable>? orderBy,
    _is.OrderByListBuilder<HazardEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HazardEvent>(
      where: where?.call(HazardEvent.t),
      orderBy: orderBy?.call(HazardEvent.t),
      orderByList: orderByList?.call(HazardEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [HazardEvent]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `HazardEvent.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<HazardEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HazardEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HazardEventTable>? orderBy,
    _is.OrderByListBuilder<HazardEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<HazardEvent>(
      where: where?.call(HazardEvent.t),
      orderBy: orderBy?.call(HazardEvent.t),
      orderByList: orderByList?.call(HazardEvent.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [HazardEvent] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<HazardEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HazardEventTable>? where,
    int? offset,
    _is.OrderByBuilder<HazardEventTable>? orderBy,
    _is.OrderByListBuilder<HazardEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HazardEvent>(
      where: where?.call(HazardEvent.t),
      orderBy: orderBy?.call(HazardEvent.t),
      orderByList: orderByList?.call(HazardEvent.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HazardEvent] by its [id] or null if no such row exists.
  Future<HazardEvent?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HazardEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HazardEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [HazardEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HazardEvent>> insert(
    _is.DatabaseSession session,
    List<HazardEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<HazardEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [HazardEvent] and returns the inserted row.
  ///
  /// The returned [HazardEvent] will have its `id` field set.
  Future<HazardEvent> insertRow(
    _is.DatabaseSession session,
    HazardEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<HazardEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [HazardEvent]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [HazardEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HazardEvent>> upsert(
    _is.DatabaseSession session,
    List<HazardEvent> rows, {
    required _is.ColumnSelections<HazardEventTable> conflictColumns,
    _is.ColumnSelections<HazardEventTable>? updateColumns,
    _is.WhereExpressionBuilder<HazardEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<HazardEvent>(
      rows,
      conflictColumns: conflictColumns(HazardEvent.t),
      updateColumns: updateColumns?.call(HazardEvent.t),
      updateWhere: updateWhere?.call(HazardEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [HazardEvent] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [HazardEvent] will have its `id` field set.
  Future<HazardEvent?> upsertRow(
    _is.DatabaseSession session,
    HazardEvent row, {
    required _is.ColumnSelections<HazardEventTable> conflictColumns,
    _is.ColumnSelections<HazardEventTable>? updateColumns,
    _is.WhereExpressionBuilder<HazardEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<HazardEvent>(
      row,
      conflictColumns: conflictColumns(HazardEvent.t),
      updateColumns: updateColumns?.call(HazardEvent.t),
      updateWhere: updateWhere?.call(HazardEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [HazardEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HazardEvent>> update(
    _is.DatabaseSession session,
    List<HazardEvent> rows, {
    _is.ColumnSelections<HazardEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<HazardEvent>(
      rows,
      columns: columns?.call(HazardEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [HazardEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HazardEvent> updateRow(
    _is.DatabaseSession session,
    HazardEvent row, {
    _is.ColumnSelections<HazardEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<HazardEvent>(
      row,
      columns: columns?.call(HazardEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HazardEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HazardEvent?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<HazardEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<HazardEvent>(
      id,
      columnValues: columnValues(HazardEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HazardEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HazardEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<HazardEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<HazardEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<HazardEventTable>? orderBy,
    _is.OrderByListBuilder<HazardEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<HazardEvent>(
      columnValues: columnValues(HazardEvent.t.updateTable),
      where: where(HazardEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HazardEvent.t),
      orderByList: orderByList?.call(HazardEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [HazardEvent]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HazardEvent>> delete(
    _is.DatabaseSession session,
    List<HazardEvent> rows, {
    _is.OrderByBuilder<HazardEventTable>? orderBy,
    _is.OrderByListBuilder<HazardEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<HazardEvent>(
      rows,
      orderBy: orderBy?.call(HazardEvent.t),
      orderByList: orderByList?.call(HazardEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [HazardEvent].
  Future<HazardEvent> deleteRow(
    _is.DatabaseSession session,
    HazardEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HazardEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<HazardEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HazardEventTable> where,
    _is.OrderByBuilder<HazardEventTable>? orderBy,
    _is.OrderByListBuilder<HazardEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<HazardEvent>(
      where: where(HazardEvent.t),
      orderBy: orderBy?.call(HazardEvent.t),
      orderByList: orderByList?.call(HazardEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<HazardEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<HazardEvent>(
      where: where?.call(HazardEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HazardEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<HazardEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HazardEvent>(
      where: where(HazardEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

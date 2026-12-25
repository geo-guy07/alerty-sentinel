/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:hello_serverpod_server/src/generated/protocol.dart'
    as _ihk6okpt;
import 'package:serverpod/serverpod.dart' as _is;
import '../hazards/hazard_event.dart' as _iw7soljd;
import '../subscriptions/subscription.dart' as _ib8hd1dj;

abstract class Alert implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Alert._({
    this.id,
    required this.hazardEventId,
    this.hazardEvent,
    required this.subscriptionId,
    this.subscription,
    required this.authUserId,
    required this.title,
    required this.message,
    required this.distanceKm,
    required this.magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) : isRead = isRead ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory Alert({
    int? id,
    required int hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent,
    required int subscriptionId,
    _ib8hd1dj.Subscription? subscription,
    required _is.UuidValue authUserId,
    required String title,
    required String message,
    required double distanceKm,
    required double magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) = _AlertImpl;

  factory Alert.fromJson(Map<String, dynamic> jsonSerialization) {
    return Alert(
      id: jsonSerialization['id'] as int?,
      hazardEventId: jsonSerialization['hazardEventId'] as int,
      hazardEvent: jsonSerialization['hazardEvent'] == null
          ? null
          : _ihk6okpt.Protocol().deserialize<_iw7soljd.HazardEvent>(
              jsonSerialization['hazardEvent'],
            ),
      subscriptionId: jsonSerialization['subscriptionId'] as int,
      subscription: jsonSerialization['subscription'] == null
          ? null
          : _ihk6okpt.Protocol().deserialize<_ib8hd1dj.Subscription>(
              jsonSerialization['subscription'],
            ),
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      title: jsonSerialization['title'] as String,
      message: jsonSerialization['message'] as String,
      distanceKm: (jsonSerialization['distanceKm'] as num).toDouble(),
      magnitude: (jsonSerialization['magnitude'] as num).toDouble(),
      isRead: jsonSerialization['isRead'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isRead']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = AlertTable();

  static const db = AlertRepository._();

  @override
  int? id;

  int hazardEventId;

  _iw7soljd.HazardEvent? hazardEvent;

  int subscriptionId;

  _ib8hd1dj.Subscription? subscription;

  _is.UuidValue authUserId;

  String title;

  String message;

  double distanceKm;

  double magnitude;

  bool isRead;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Alert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Alert copyWith({
    int? id,
    int? hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent = const _UndefinedAlert$hazardEvent(),
    int? subscriptionId,
    _ib8hd1dj.Subscription? subscription = const _UndefinedAlert$subscription(),
    _is.UuidValue? authUserId,
    String? title,
    String? message,
    double? distanceKm,
    double? magnitude,
    bool? isRead,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Alert',
      if (id != null) 'id': id,
      'hazardEventId': hazardEventId,
      if (hazardEvent != null) 'hazardEvent': hazardEvent?.toJson(),
      'subscriptionId': subscriptionId,
      if (subscription != null) 'subscription': subscription?.toJson(),
      'authUserId': authUserId.toJson(),
      'title': title,
      'message': message,
      'distanceKm': distanceKm,
      'magnitude': magnitude,
      'isRead': isRead,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Alert',
      if (id != null) 'id': id,
      'hazardEventId': hazardEventId,
      if (hazardEvent != null) 'hazardEvent': hazardEvent?.toJsonForProtocol(),
      'subscriptionId': subscriptionId,
      if (subscription != null)
        'subscription': subscription?.toJsonForProtocol(),
      'authUserId': authUserId.toJson(),
      'title': title,
      'message': message,
      'distanceKm': distanceKm,
      'magnitude': magnitude,
      'isRead': isRead,
      'createdAt': createdAt.toJson(),
    };
  }

  static AlertInclude include({
    _iw7soljd.HazardEventInclude? hazardEvent,
    _ib8hd1dj.SubscriptionInclude? subscription,
  }) {
    return AlertInclude._(
      hazardEvent: hazardEvent,
      subscription: subscription,
    );
  }

  static AlertIncludeList includeList({
    _is.WhereExpressionBuilder<AlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AlertTable>? orderBy,
    _is.OrderByListBuilder<AlertTable>? orderByList,
    AlertInclude? include,
  }) {
    return AlertIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Alert.t),
      orderByList: orderByList?.call(Alert.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedAlert$hazardEvent extends _is.UndefinedSentinel
    implements _iw7soljd.HazardEvent {
  const _UndefinedAlert$hazardEvent();
}

class _UndefinedAlert$subscription extends _is.UndefinedSentinel
    implements _ib8hd1dj.Subscription {
  const _UndefinedAlert$subscription();
}

class _AlertImpl extends Alert {
  _AlertImpl({
    int? id,
    required int hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent,
    required int subscriptionId,
    _ib8hd1dj.Subscription? subscription,
    required _is.UuidValue authUserId,
    required String title,
    required String message,
    required double distanceKm,
    required double magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) : super._(
         id: id,
         hazardEventId: hazardEventId,
         hazardEvent: hazardEvent,
         subscriptionId: subscriptionId,
         subscription: subscription,
         authUserId: authUserId,
         title: title,
         message: message,
         distanceKm: distanceKm,
         magnitude: magnitude,
         isRead: isRead,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Alert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Alert copyWith({
    Object? id = _Undefined,
    int? hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent = const _UndefinedAlert$hazardEvent(),
    int? subscriptionId,
    _ib8hd1dj.Subscription? subscription = const _UndefinedAlert$subscription(),
    _is.UuidValue? authUserId,
    String? title,
    String? message,
    double? distanceKm,
    double? magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return Alert(
      id: id is int? ? id : this.id,
      hazardEventId: hazardEventId ?? this.hazardEventId,
      hazardEvent: hazardEvent is _is.UndefinedSentinel
          ? this.hazardEvent?.copyWith()
          : hazardEvent,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      subscription: subscription is _is.UndefinedSentinel
          ? this.subscription?.copyWith()
          : subscription,
      authUserId: authUserId ?? this.authUserId,
      title: title ?? this.title,
      message: message ?? this.message,
      distanceKm: distanceKm ?? this.distanceKm,
      magnitude: magnitude ?? this.magnitude,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AlertUpdateTable extends _is.UpdateTable<AlertTable> {
  AlertUpdateTable(super.table);

  _is.ColumnValue<int, int> hazardEventId(int value) => _is.ColumnValue(
    table.hazardEventId,
    value,
  );

  _is.ColumnValue<int, int> subscriptionId(int value) => _is.ColumnValue(
    table.subscriptionId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> message(String value) => _is.ColumnValue(
    table.message,
    value,
  );

  _is.ColumnValue<double, double> distanceKm(double value) => _is.ColumnValue(
    table.distanceKm,
    value,
  );

  _is.ColumnValue<double, double> magnitude(double value) => _is.ColumnValue(
    table.magnitude,
    value,
  );

  _is.ColumnValue<bool, bool> isRead(bool value) => _is.ColumnValue(
    table.isRead,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class AlertTable extends _is.Table<int?> {
  AlertTable({super.tableRelation}) : super(tableName: 'alert') {
    updateTable = AlertUpdateTable(this);
    hazardEventId = _is.ColumnInt(
      'hazardEventId',
      this,
    );
    subscriptionId = _is.ColumnInt(
      'subscriptionId',
      this,
    );
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    message = _is.ColumnString(
      'message',
      this,
    );
    distanceKm = _is.ColumnDouble(
      'distanceKm',
      this,
    );
    magnitude = _is.ColumnDouble(
      'magnitude',
      this,
    );
    isRead = _is.ColumnBool(
      'isRead',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final AlertUpdateTable updateTable;

  late final _is.ColumnInt hazardEventId;

  _iw7soljd.HazardEventTable? _hazardEvent;

  late final _is.ColumnInt subscriptionId;

  _ib8hd1dj.SubscriptionTable? _subscription;

  late final _is.ColumnUuid authUserId;

  late final _is.ColumnString title;

  late final _is.ColumnString message;

  late final _is.ColumnDouble distanceKm;

  late final _is.ColumnDouble magnitude;

  late final _is.ColumnBool isRead;

  late final _is.ColumnDateTime createdAt;

  _iw7soljd.HazardEventTable get hazardEvent {
    if (_hazardEvent != null) return _hazardEvent!;
    _hazardEvent = _is.createRelationTable(
      relationFieldName: 'hazardEvent',
      field: Alert.t.hazardEventId,
      foreignField: _iw7soljd.HazardEvent.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iw7soljd.HazardEventTable(tableRelation: foreignTableRelation),
    );
    return _hazardEvent!;
  }

  _ib8hd1dj.SubscriptionTable get subscription {
    if (_subscription != null) return _subscription!;
    _subscription = _is.createRelationTable(
      relationFieldName: 'subscription',
      field: Alert.t.subscriptionId,
      foreignField: _ib8hd1dj.Subscription.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ib8hd1dj.SubscriptionTable(tableRelation: foreignTableRelation),
    );
    return _subscription!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    hazardEventId,
    subscriptionId,
    authUserId,
    title,
    message,
    distanceKm,
    magnitude,
    isRead,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'hazardEvent') {
      return hazardEvent;
    }
    if (relationField == 'subscription') {
      return subscription;
    }
    return null;
  }
}

class AlertInclude extends _is.IncludeObject {
  AlertInclude._({
    _iw7soljd.HazardEventInclude? hazardEvent,
    _ib8hd1dj.SubscriptionInclude? subscription,
  }) {
    _hazardEvent = hazardEvent;
    _subscription = subscription;
  }

  _iw7soljd.HazardEventInclude? _hazardEvent;

  _ib8hd1dj.SubscriptionInclude? _subscription;

  @override
  Map<String, _is.Include?> get includes => {
    'hazardEvent': _hazardEvent,
    'subscription': _subscription,
  };

  @override
  _is.Table<int?> get table => Alert.t;
}

class AlertIncludeList extends _is.IncludeList {
  AlertIncludeList._({
    _is.WhereExpressionBuilder<AlertTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Alert.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Alert.t;
}

class AlertRepository {
  const AlertRepository._();

  final attachRow = const AlertAttachRowRepository._();

  /// Returns a list of [Alert]s matching the given query parameters.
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
  Future<List<Alert>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AlertTable>? orderBy,
    _is.OrderByListBuilder<AlertTable>? orderByList,
    _is.Transaction? transaction,
    AlertInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Alert>(
      where: where?.call(Alert.t),
      orderBy: orderBy?.call(Alert.t),
      orderByList: orderByList?.call(Alert.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Alert]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Alert.t`.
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
  _ida.Stream<List<Alert>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AlertTable>? orderBy,
    _is.OrderByListBuilder<AlertTable>? orderByList,
    AlertInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Alert>(
      where: where?.call(Alert.t),
      orderBy: orderBy?.call(Alert.t),
      orderByList: orderByList?.call(Alert.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Alert] matching the given query parameters.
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
  Future<Alert?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AlertTable>? where,
    int? offset,
    _is.OrderByBuilder<AlertTable>? orderBy,
    _is.OrderByListBuilder<AlertTable>? orderByList,
    _is.Transaction? transaction,
    AlertInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Alert>(
      where: where?.call(Alert.t),
      orderBy: orderBy?.call(Alert.t),
      orderByList: orderByList?.call(Alert.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Alert] by its [id] or null if no such row exists.
  Future<Alert?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    AlertInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Alert>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Alert]s in the list and returns the inserted rows.
  ///
  /// The returned [Alert]s will have their `id` fields set.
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
  Future<List<Alert>> insert(
    _is.DatabaseSession session,
    List<Alert> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Alert>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Alert] and returns the inserted row.
  ///
  /// The returned [Alert] will have its `id` field set.
  Future<Alert> insertRow(
    _is.DatabaseSession session,
    Alert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Alert>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Alert]s in the list and returns the resulting rows.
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
  /// The returned [Alert]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Alert>> upsert(
    _is.DatabaseSession session,
    List<Alert> rows, {
    required _is.ColumnSelections<AlertTable> conflictColumns,
    _is.ColumnSelections<AlertTable>? updateColumns,
    _is.WhereExpressionBuilder<AlertTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Alert>(
      rows,
      conflictColumns: conflictColumns(Alert.t),
      updateColumns: updateColumns?.call(Alert.t),
      updateWhere: updateWhere?.call(Alert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Alert] and returns the resulting row.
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
  /// The returned [Alert] will have its `id` field set.
  Future<Alert?> upsertRow(
    _is.DatabaseSession session,
    Alert row, {
    required _is.ColumnSelections<AlertTable> conflictColumns,
    _is.ColumnSelections<AlertTable>? updateColumns,
    _is.WhereExpressionBuilder<AlertTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Alert>(
      row,
      conflictColumns: conflictColumns(Alert.t),
      updateColumns: updateColumns?.call(Alert.t),
      updateWhere: updateWhere?.call(Alert.t),
      transaction: transaction,
    );
  }

  /// Updates all [Alert]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Alert>> update(
    _is.DatabaseSession session,
    List<Alert> rows, {
    _is.ColumnSelections<AlertTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Alert>(
      rows,
      columns: columns?.call(Alert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Alert]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Alert> updateRow(
    _is.DatabaseSession session,
    Alert row, {
    _is.ColumnSelections<AlertTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Alert>(
      row,
      columns: columns?.call(Alert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Alert] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Alert?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AlertUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Alert>(
      id,
      columnValues: columnValues(Alert.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Alert]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Alert>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AlertUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AlertTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AlertTable>? orderBy,
    _is.OrderByListBuilder<AlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Alert>(
      columnValues: columnValues(Alert.t.updateTable),
      where: where(Alert.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Alert.t),
      orderByList: orderByList?.call(Alert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Alert]s in the list and returns the deleted rows.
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
  Future<List<Alert>> delete(
    _is.DatabaseSession session,
    List<Alert> rows, {
    _is.OrderByBuilder<AlertTable>? orderBy,
    _is.OrderByListBuilder<AlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Alert>(
      rows,
      orderBy: orderBy?.call(Alert.t),
      orderByList: orderByList?.call(Alert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Alert].
  Future<Alert> deleteRow(
    _is.DatabaseSession session,
    Alert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Alert>(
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
  Future<List<Alert>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AlertTable> where,
    _is.OrderByBuilder<AlertTable>? orderBy,
    _is.OrderByListBuilder<AlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Alert>(
      where: where(Alert.t),
      orderBy: orderBy?.call(Alert.t),
      orderByList: orderByList?.call(Alert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AlertTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Alert>(
      where: where?.call(Alert.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Alert] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AlertTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Alert>(
      where: where(Alert.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class AlertAttachRowRepository {
  const AlertAttachRowRepository._();

  /// Creates a relation between the given [Alert] and [HazardEvent]
  /// by setting the [Alert]'s foreign key `hazardEventId` to refer to the [HazardEvent].
  Future<void> hazardEvent(
    _is.DatabaseSession session,
    Alert alert,
    _iw7soljd.HazardEvent hazardEvent, {
    _is.Transaction? transaction,
  }) async {
    if (alert.id == null) {
      throw ArgumentError.notNull('alert.id');
    }
    if (hazardEvent.id == null) {
      throw ArgumentError.notNull('hazardEvent.id');
    }

    var $alert = alert.copyWith(hazardEventId: hazardEvent.id);
    await session.db.updateRow<Alert>(
      $alert,
      columns: [Alert.t.hazardEventId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Alert] and [Subscription]
  /// by setting the [Alert]'s foreign key `subscriptionId` to refer to the [Subscription].
  Future<void> subscription(
    _is.DatabaseSession session,
    Alert alert,
    _ib8hd1dj.Subscription subscription, {
    _is.Transaction? transaction,
  }) async {
    if (alert.id == null) {
      throw ArgumentError.notNull('alert.id');
    }
    if (subscription.id == null) {
      throw ArgumentError.notNull('subscription.id');
    }

    var $alert = alert.copyWith(subscriptionId: subscription.id);
    await session.db.updateRow<Alert>(
      $alert,
      columns: [Alert.t.subscriptionId],
      transaction: transaction,
    );
  }
}

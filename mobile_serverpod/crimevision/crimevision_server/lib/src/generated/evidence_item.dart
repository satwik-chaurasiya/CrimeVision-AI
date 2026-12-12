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

/// Uploaded multimodal evidence item (image, video, audio) and its analysis JSON.
abstract class EvidenceItem
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  EvidenceItem._({
    this.id,
    required this.evidenceUid,
    required this.caseUid,
    required this.originalFilename,
    required this.storedFilename,
    required this.mediaType,
    required this.storagePath,
    required this.sizeBytes,
    required this.analysisJson,
    required this.createdAt,
  });

  factory EvidenceItem({
    int? id,
    required String evidenceUid,
    required String caseUid,
    required String originalFilename,
    required String storedFilename,
    required String mediaType,
    required String storagePath,
    required int sizeBytes,
    required String analysisJson,
    required DateTime createdAt,
  }) = _EvidenceItemImpl;

  factory EvidenceItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return EvidenceItem(
      id: jsonSerialization['id'] as int?,
      evidenceUid: jsonSerialization['evidenceUid'] as String,
      caseUid: jsonSerialization['caseUid'] as String,
      originalFilename: jsonSerialization['originalFilename'] as String,
      storedFilename: jsonSerialization['storedFilename'] as String,
      mediaType: jsonSerialization['mediaType'] as String,
      storagePath: jsonSerialization['storagePath'] as String,
      sizeBytes: jsonSerialization['sizeBytes'] as int,
      analysisJson: jsonSerialization['analysisJson'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = EvidenceItemTable();

  static const db = EvidenceItemRepository._();

  @override
  int? id;

  String evidenceUid;

  String caseUid;

  String originalFilename;

  String storedFilename;

  String mediaType;

  String storagePath;

  int sizeBytes;

  String analysisJson;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [EvidenceItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  EvidenceItem copyWith({
    int? id,
    String? evidenceUid,
    String? caseUid,
    String? originalFilename,
    String? storedFilename,
    String? mediaType,
    String? storagePath,
    int? sizeBytes,
    String? analysisJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EvidenceItem',
      if (id != null) 'id': id,
      'evidenceUid': evidenceUid,
      'caseUid': caseUid,
      'originalFilename': originalFilename,
      'storedFilename': storedFilename,
      'mediaType': mediaType,
      'storagePath': storagePath,
      'sizeBytes': sizeBytes,
      'analysisJson': analysisJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EvidenceItem',
      if (id != null) 'id': id,
      'evidenceUid': evidenceUid,
      'caseUid': caseUid,
      'originalFilename': originalFilename,
      'storedFilename': storedFilename,
      'mediaType': mediaType,
      'storagePath': storagePath,
      'sizeBytes': sizeBytes,
      'analysisJson': analysisJson,
      'createdAt': createdAt.toJson(),
    };
  }

  static EvidenceItemInclude include() {
    return EvidenceItemInclude._();
  }

  static EvidenceItemIncludeList includeList({
    _is.WhereExpressionBuilder<EvidenceItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EvidenceItemTable>? orderBy,
    _is.OrderByListBuilder<EvidenceItemTable>? orderByList,
    EvidenceItemInclude? include,
  }) {
    return EvidenceItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EvidenceItem.t),
      orderByList: orderByList?.call(EvidenceItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EvidenceItemImpl extends EvidenceItem {
  _EvidenceItemImpl({
    int? id,
    required String evidenceUid,
    required String caseUid,
    required String originalFilename,
    required String storedFilename,
    required String mediaType,
    required String storagePath,
    required int sizeBytes,
    required String analysisJson,
    required DateTime createdAt,
  }) : super._(
         id: id,
         evidenceUid: evidenceUid,
         caseUid: caseUid,
         originalFilename: originalFilename,
         storedFilename: storedFilename,
         mediaType: mediaType,
         storagePath: storagePath,
         sizeBytes: sizeBytes,
         analysisJson: analysisJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [EvidenceItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  EvidenceItem copyWith({
    Object? id = _Undefined,
    String? evidenceUid,
    String? caseUid,
    String? originalFilename,
    String? storedFilename,
    String? mediaType,
    String? storagePath,
    int? sizeBytes,
    String? analysisJson,
    DateTime? createdAt,
  }) {
    return EvidenceItem(
      id: id is int? ? id : this.id,
      evidenceUid: evidenceUid ?? this.evidenceUid,
      caseUid: caseUid ?? this.caseUid,
      originalFilename: originalFilename ?? this.originalFilename,
      storedFilename: storedFilename ?? this.storedFilename,
      mediaType: mediaType ?? this.mediaType,
      storagePath: storagePath ?? this.storagePath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      analysisJson: analysisJson ?? this.analysisJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class EvidenceItemUpdateTable extends _is.UpdateTable<EvidenceItemTable> {
  EvidenceItemUpdateTable(super.table);

  _is.ColumnValue<String, String> evidenceUid(String value) => _is.ColumnValue(
    table.evidenceUid,
    value,
  );

  _is.ColumnValue<String, String> caseUid(String value) => _is.ColumnValue(
    table.caseUid,
    value,
  );

  _is.ColumnValue<String, String> originalFilename(String value) =>
      _is.ColumnValue(
        table.originalFilename,
        value,
      );

  _is.ColumnValue<String, String> storedFilename(String value) =>
      _is.ColumnValue(
        table.storedFilename,
        value,
      );

  _is.ColumnValue<String, String> mediaType(String value) => _is.ColumnValue(
    table.mediaType,
    value,
  );

  _is.ColumnValue<String, String> storagePath(String value) => _is.ColumnValue(
    table.storagePath,
    value,
  );

  _is.ColumnValue<int, int> sizeBytes(int value) => _is.ColumnValue(
    table.sizeBytes,
    value,
  );

  _is.ColumnValue<String, String> analysisJson(String value) => _is.ColumnValue(
    table.analysisJson,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class EvidenceItemTable extends _is.Table<int?> {
  EvidenceItemTable({super.tableRelation})
    : super(tableName: 'evidence_items') {
    updateTable = EvidenceItemUpdateTable(this);
    evidenceUid = _is.ColumnString(
      'evidenceUid',
      this,
    );
    caseUid = _is.ColumnString(
      'caseUid',
      this,
    );
    originalFilename = _is.ColumnString(
      'originalFilename',
      this,
    );
    storedFilename = _is.ColumnString(
      'storedFilename',
      this,
    );
    mediaType = _is.ColumnString(
      'mediaType',
      this,
    );
    storagePath = _is.ColumnString(
      'storagePath',
      this,
    );
    sizeBytes = _is.ColumnInt(
      'sizeBytes',
      this,
    );
    analysisJson = _is.ColumnString(
      'analysisJson',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final EvidenceItemUpdateTable updateTable;

  late final _is.ColumnString evidenceUid;

  late final _is.ColumnString caseUid;

  late final _is.ColumnString originalFilename;

  late final _is.ColumnString storedFilename;

  late final _is.ColumnString mediaType;

  late final _is.ColumnString storagePath;

  late final _is.ColumnInt sizeBytes;

  late final _is.ColumnString analysisJson;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    evidenceUid,
    caseUid,
    originalFilename,
    storedFilename,
    mediaType,
    storagePath,
    sizeBytes,
    analysisJson,
    createdAt,
  ];
}

class EvidenceItemInclude extends _is.IncludeObject {
  EvidenceItemInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => EvidenceItem.t;
}

class EvidenceItemIncludeList extends _is.IncludeList {
  EvidenceItemIncludeList._({
    _is.WhereExpressionBuilder<EvidenceItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(EvidenceItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => EvidenceItem.t;
}

class EvidenceItemRepository {
  const EvidenceItemRepository._();

  /// Returns a list of [EvidenceItem]s matching the given query parameters.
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
  Future<List<EvidenceItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EvidenceItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EvidenceItemTable>? orderBy,
    _is.OrderByListBuilder<EvidenceItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<EvidenceItem>(
      where: where?.call(EvidenceItem.t),
      orderBy: orderBy?.call(EvidenceItem.t),
      orderByList: orderByList?.call(EvidenceItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [EvidenceItem]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `EvidenceItem.t`.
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
  _ida.Stream<List<EvidenceItem>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EvidenceItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EvidenceItemTable>? orderBy,
    _is.OrderByListBuilder<EvidenceItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<EvidenceItem>(
      where: where?.call(EvidenceItem.t),
      orderBy: orderBy?.call(EvidenceItem.t),
      orderByList: orderByList?.call(EvidenceItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [EvidenceItem] matching the given query parameters.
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
  Future<EvidenceItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EvidenceItemTable>? where,
    int? offset,
    _is.OrderByBuilder<EvidenceItemTable>? orderBy,
    _is.OrderByListBuilder<EvidenceItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<EvidenceItem>(
      where: where?.call(EvidenceItem.t),
      orderBy: orderBy?.call(EvidenceItem.t),
      orderByList: orderByList?.call(EvidenceItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [EvidenceItem] by its [id] or null if no such row exists.
  Future<EvidenceItem?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<EvidenceItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [EvidenceItem]s in the list and returns the inserted rows.
  ///
  /// The returned [EvidenceItem]s will have their `id` fields set.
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
  Future<List<EvidenceItem>> insert(
    _is.DatabaseSession session,
    List<EvidenceItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<EvidenceItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [EvidenceItem] and returns the inserted row.
  ///
  /// The returned [EvidenceItem] will have its `id` field set.
  Future<EvidenceItem> insertRow(
    _is.DatabaseSession session,
    EvidenceItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<EvidenceItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [EvidenceItem]s in the list and returns the resulting rows.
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
  /// The returned [EvidenceItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EvidenceItem>> upsert(
    _is.DatabaseSession session,
    List<EvidenceItem> rows, {
    required _is.ColumnSelections<EvidenceItemTable> conflictColumns,
    _is.ColumnSelections<EvidenceItemTable>? updateColumns,
    _is.WhereExpressionBuilder<EvidenceItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<EvidenceItem>(
      rows,
      conflictColumns: conflictColumns(EvidenceItem.t),
      updateColumns: updateColumns?.call(EvidenceItem.t),
      updateWhere: updateWhere?.call(EvidenceItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [EvidenceItem] and returns the resulting row.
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
  /// The returned [EvidenceItem] will have its `id` field set.
  Future<EvidenceItem?> upsertRow(
    _is.DatabaseSession session,
    EvidenceItem row, {
    required _is.ColumnSelections<EvidenceItemTable> conflictColumns,
    _is.ColumnSelections<EvidenceItemTable>? updateColumns,
    _is.WhereExpressionBuilder<EvidenceItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<EvidenceItem>(
      row,
      conflictColumns: conflictColumns(EvidenceItem.t),
      updateColumns: updateColumns?.call(EvidenceItem.t),
      updateWhere: updateWhere?.call(EvidenceItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [EvidenceItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EvidenceItem>> update(
    _is.DatabaseSession session,
    List<EvidenceItem> rows, {
    _is.ColumnSelections<EvidenceItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<EvidenceItem>(
      rows,
      columns: columns?.call(EvidenceItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [EvidenceItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<EvidenceItem> updateRow(
    _is.DatabaseSession session,
    EvidenceItem row, {
    _is.ColumnSelections<EvidenceItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<EvidenceItem>(
      row,
      columns: columns?.call(EvidenceItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EvidenceItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<EvidenceItem?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<EvidenceItemUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<EvidenceItem>(
      id,
      columnValues: columnValues(EvidenceItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [EvidenceItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EvidenceItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<EvidenceItemUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<EvidenceItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EvidenceItemTable>? orderBy,
    _is.OrderByListBuilder<EvidenceItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<EvidenceItem>(
      columnValues: columnValues(EvidenceItem.t.updateTable),
      where: where(EvidenceItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EvidenceItem.t),
      orderByList: orderByList?.call(EvidenceItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [EvidenceItem]s in the list and returns the deleted rows.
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
  Future<List<EvidenceItem>> delete(
    _is.DatabaseSession session,
    List<EvidenceItem> rows, {
    _is.OrderByBuilder<EvidenceItemTable>? orderBy,
    _is.OrderByListBuilder<EvidenceItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<EvidenceItem>(
      rows,
      orderBy: orderBy?.call(EvidenceItem.t),
      orderByList: orderByList?.call(EvidenceItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [EvidenceItem].
  Future<EvidenceItem> deleteRow(
    _is.DatabaseSession session,
    EvidenceItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<EvidenceItem>(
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
  Future<List<EvidenceItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EvidenceItemTable> where,
    _is.OrderByBuilder<EvidenceItemTable>? orderBy,
    _is.OrderByListBuilder<EvidenceItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<EvidenceItem>(
      where: where(EvidenceItem.t),
      orderBy: orderBy?.call(EvidenceItem.t),
      orderByList: orderByList?.call(EvidenceItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EvidenceItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<EvidenceItem>(
      where: where?.call(EvidenceItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [EvidenceItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EvidenceItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<EvidenceItem>(
      where: where(EvidenceItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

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

/// Contact or support inquiry submitted from the application.
abstract class ContactSubmission
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ContactSubmission._({
    this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    required this.createdAt,
  });

  factory ContactSubmission({
    int? id,
    required String name,
    required String email,
    required String subject,
    required String message,
    required DateTime createdAt,
  }) = _ContactSubmissionImpl;

  factory ContactSubmission.fromJson(Map<String, dynamic> jsonSerialization) {
    return ContactSubmission(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      email: jsonSerialization['email'] as String,
      subject: jsonSerialization['subject'] as String,
      message: jsonSerialization['message'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = ContactSubmissionTable();

  static const db = ContactSubmissionRepository._();

  @override
  int? id;

  String name;

  String email;

  String subject;

  String message;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ContactSubmission]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ContactSubmission copyWith({
    int? id,
    String? name,
    String? email,
    String? subject,
    String? message,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ContactSubmission',
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ContactSubmission',
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
      'createdAt': createdAt.toJson(),
    };
  }

  static ContactSubmissionInclude include() {
    return ContactSubmissionInclude._();
  }

  static ContactSubmissionIncludeList includeList({
    _is.WhereExpressionBuilder<ContactSubmissionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ContactSubmissionTable>? orderBy,
    _is.OrderByListBuilder<ContactSubmissionTable>? orderByList,
    ContactSubmissionInclude? include,
  }) {
    return ContactSubmissionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ContactSubmission.t),
      orderByList: orderByList?.call(ContactSubmission.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ContactSubmissionImpl extends ContactSubmission {
  _ContactSubmissionImpl({
    int? id,
    required String name,
    required String email,
    required String subject,
    required String message,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         email: email,
         subject: subject,
         message: message,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ContactSubmission]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ContactSubmission copyWith({
    Object? id = _Undefined,
    String? name,
    String? email,
    String? subject,
    String? message,
    DateTime? createdAt,
  }) {
    return ContactSubmission(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ContactSubmissionUpdateTable
    extends _is.UpdateTable<ContactSubmissionTable> {
  ContactSubmissionUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> email(String value) => _is.ColumnValue(
    table.email,
    value,
  );

  _is.ColumnValue<String, String> subject(String value) => _is.ColumnValue(
    table.subject,
    value,
  );

  _is.ColumnValue<String, String> message(String value) => _is.ColumnValue(
    table.message,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class ContactSubmissionTable extends _is.Table<int?> {
  ContactSubmissionTable({super.tableRelation})
    : super(tableName: 'contact_submissions') {
    updateTable = ContactSubmissionUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    email = _is.ColumnString(
      'email',
      this,
    );
    subject = _is.ColumnString(
      'subject',
      this,
    );
    message = _is.ColumnString(
      'message',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final ContactSubmissionUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnString email;

  late final _is.ColumnString subject;

  late final _is.ColumnString message;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    email,
    subject,
    message,
    createdAt,
  ];
}

class ContactSubmissionInclude extends _is.IncludeObject {
  ContactSubmissionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ContactSubmission.t;
}

class ContactSubmissionIncludeList extends _is.IncludeList {
  ContactSubmissionIncludeList._({
    _is.WhereExpressionBuilder<ContactSubmissionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ContactSubmission.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ContactSubmission.t;
}

class ContactSubmissionRepository {
  const ContactSubmissionRepository._();

  /// Returns a list of [ContactSubmission]s matching the given query parameters.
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
  Future<List<ContactSubmission>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ContactSubmissionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ContactSubmissionTable>? orderBy,
    _is.OrderByListBuilder<ContactSubmissionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ContactSubmission>(
      where: where?.call(ContactSubmission.t),
      orderBy: orderBy?.call(ContactSubmission.t),
      orderByList: orderByList?.call(ContactSubmission.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ContactSubmission]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ContactSubmission.t`.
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
  _ida.Stream<List<ContactSubmission>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ContactSubmissionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ContactSubmissionTable>? orderBy,
    _is.OrderByListBuilder<ContactSubmissionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ContactSubmission>(
      where: where?.call(ContactSubmission.t),
      orderBy: orderBy?.call(ContactSubmission.t),
      orderByList: orderByList?.call(ContactSubmission.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ContactSubmission] matching the given query parameters.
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
  Future<ContactSubmission?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ContactSubmissionTable>? where,
    int? offset,
    _is.OrderByBuilder<ContactSubmissionTable>? orderBy,
    _is.OrderByListBuilder<ContactSubmissionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ContactSubmission>(
      where: where?.call(ContactSubmission.t),
      orderBy: orderBy?.call(ContactSubmission.t),
      orderByList: orderByList?.call(ContactSubmission.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ContactSubmission] by its [id] or null if no such row exists.
  Future<ContactSubmission?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ContactSubmission>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ContactSubmission]s in the list and returns the inserted rows.
  ///
  /// The returned [ContactSubmission]s will have their `id` fields set.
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
  Future<List<ContactSubmission>> insert(
    _is.DatabaseSession session,
    List<ContactSubmission> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ContactSubmission>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ContactSubmission] and returns the inserted row.
  ///
  /// The returned [ContactSubmission] will have its `id` field set.
  Future<ContactSubmission> insertRow(
    _is.DatabaseSession session,
    ContactSubmission row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ContactSubmission>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ContactSubmission]s in the list and returns the resulting rows.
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
  /// The returned [ContactSubmission]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ContactSubmission>> upsert(
    _is.DatabaseSession session,
    List<ContactSubmission> rows, {
    required _is.ColumnSelections<ContactSubmissionTable> conflictColumns,
    _is.ColumnSelections<ContactSubmissionTable>? updateColumns,
    _is.WhereExpressionBuilder<ContactSubmissionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ContactSubmission>(
      rows,
      conflictColumns: conflictColumns(ContactSubmission.t),
      updateColumns: updateColumns?.call(ContactSubmission.t),
      updateWhere: updateWhere?.call(ContactSubmission.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ContactSubmission] and returns the resulting row.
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
  /// The returned [ContactSubmission] will have its `id` field set.
  Future<ContactSubmission?> upsertRow(
    _is.DatabaseSession session,
    ContactSubmission row, {
    required _is.ColumnSelections<ContactSubmissionTable> conflictColumns,
    _is.ColumnSelections<ContactSubmissionTable>? updateColumns,
    _is.WhereExpressionBuilder<ContactSubmissionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ContactSubmission>(
      row,
      conflictColumns: conflictColumns(ContactSubmission.t),
      updateColumns: updateColumns?.call(ContactSubmission.t),
      updateWhere: updateWhere?.call(ContactSubmission.t),
      transaction: transaction,
    );
  }

  /// Updates all [ContactSubmission]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ContactSubmission>> update(
    _is.DatabaseSession session,
    List<ContactSubmission> rows, {
    _is.ColumnSelections<ContactSubmissionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ContactSubmission>(
      rows,
      columns: columns?.call(ContactSubmission.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ContactSubmission]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ContactSubmission> updateRow(
    _is.DatabaseSession session,
    ContactSubmission row, {
    _is.ColumnSelections<ContactSubmissionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ContactSubmission>(
      row,
      columns: columns?.call(ContactSubmission.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ContactSubmission] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ContactSubmission?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ContactSubmissionUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ContactSubmission>(
      id,
      columnValues: columnValues(ContactSubmission.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ContactSubmission]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ContactSubmission>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ContactSubmissionUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ContactSubmissionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ContactSubmissionTable>? orderBy,
    _is.OrderByListBuilder<ContactSubmissionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ContactSubmission>(
      columnValues: columnValues(ContactSubmission.t.updateTable),
      where: where(ContactSubmission.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ContactSubmission.t),
      orderByList: orderByList?.call(ContactSubmission.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ContactSubmission]s in the list and returns the deleted rows.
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
  Future<List<ContactSubmission>> delete(
    _is.DatabaseSession session,
    List<ContactSubmission> rows, {
    _is.OrderByBuilder<ContactSubmissionTable>? orderBy,
    _is.OrderByListBuilder<ContactSubmissionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ContactSubmission>(
      rows,
      orderBy: orderBy?.call(ContactSubmission.t),
      orderByList: orderByList?.call(ContactSubmission.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ContactSubmission].
  Future<ContactSubmission> deleteRow(
    _is.DatabaseSession session,
    ContactSubmission row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ContactSubmission>(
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
  Future<List<ContactSubmission>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ContactSubmissionTable> where,
    _is.OrderByBuilder<ContactSubmissionTable>? orderBy,
    _is.OrderByListBuilder<ContactSubmissionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ContactSubmission>(
      where: where(ContactSubmission.t),
      orderBy: orderBy?.call(ContactSubmission.t),
      orderByList: orderByList?.call(ContactSubmission.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ContactSubmissionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ContactSubmission>(
      where: where?.call(ContactSubmission.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ContactSubmission] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ContactSubmissionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ContactSubmission>(
      where: where(ContactSubmission.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

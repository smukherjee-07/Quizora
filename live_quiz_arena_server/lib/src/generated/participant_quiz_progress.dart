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

abstract class ParticipantQuizProgress
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ParticipantQuizProgress._({
    this.id,
    required this.quizId,
    required this.roomId,
    required this.participantId,
    required this.currentQuestionIndex,
    this.currentQuestionId,
    this.questionStartedAt,
    this.questionEndsAt,
    required this.isCompleted,
    this.completedAt,
  });

  factory ParticipantQuizProgress({
    int? id,
    required int quizId,
    required int roomId,
    required int participantId,
    required int currentQuestionIndex,
    int? currentQuestionId,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required bool isCompleted,
    DateTime? completedAt,
  }) = _ParticipantQuizProgressImpl;

  factory ParticipantQuizProgress.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ParticipantQuizProgress(
      id: jsonSerialization['id'] as int?,
      quizId: jsonSerialization['quizId'] as int,
      roomId: jsonSerialization['roomId'] as int,
      participantId: jsonSerialization['participantId'] as int,
      currentQuestionIndex: jsonSerialization['currentQuestionIndex'] as int,
      currentQuestionId: jsonSerialization['currentQuestionId'] as int?,
      questionStartedAt: jsonSerialization['questionStartedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['questionStartedAt'],
            ),
      questionEndsAt: jsonSerialization['questionEndsAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['questionEndsAt'],
            ),
      isCompleted: _is.BoolJsonExtension.fromJson(
        jsonSerialization['isCompleted'],
      ),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
    );
  }

  static final t = ParticipantQuizProgressTable();

  static const db = ParticipantQuizProgressRepository._();

  @override
  int? id;

  int quizId;

  int roomId;

  int participantId;

  int currentQuestionIndex;

  int? currentQuestionId;

  DateTime? questionStartedAt;

  DateTime? questionEndsAt;

  bool isCompleted;

  DateTime? completedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ParticipantQuizProgress]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ParticipantQuizProgress copyWith({
    int? id,
    int? quizId,
    int? roomId,
    int? participantId,
    int? currentQuestionIndex,
    int? currentQuestionId,
    DateTime? questionStartedAt = const _is.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _is.$UndefinedDateTime(),
    bool? isCompleted,
    DateTime? completedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ParticipantQuizProgress',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'participantId': participantId,
      'currentQuestionIndex': currentQuestionIndex,
      if (currentQuestionId != null) 'currentQuestionId': currentQuestionId,
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ParticipantQuizProgress',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'participantId': participantId,
      'currentQuestionIndex': currentQuestionIndex,
      if (currentQuestionId != null) 'currentQuestionId': currentQuestionId,
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  static ParticipantQuizProgressInclude include() {
    return ParticipantQuizProgressInclude._();
  }

  static ParticipantQuizProgressIncludeList includeList({
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ParticipantQuizProgressTable>? orderBy,
    _is.OrderByListBuilder<ParticipantQuizProgressTable>? orderByList,
    ParticipantQuizProgressInclude? include,
  }) {
    return ParticipantQuizProgressIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ParticipantQuizProgress.t),
      orderByList: orderByList?.call(ParticipantQuizProgress.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ParticipantQuizProgressImpl extends ParticipantQuizProgress {
  _ParticipantQuizProgressImpl({
    int? id,
    required int quizId,
    required int roomId,
    required int participantId,
    required int currentQuestionIndex,
    int? currentQuestionId,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required bool isCompleted,
    DateTime? completedAt,
  }) : super._(
         id: id,
         quizId: quizId,
         roomId: roomId,
         participantId: participantId,
         currentQuestionIndex: currentQuestionIndex,
         currentQuestionId: currentQuestionId,
         questionStartedAt: questionStartedAt,
         questionEndsAt: questionEndsAt,
         isCompleted: isCompleted,
         completedAt: completedAt,
       );

  /// Returns a shallow copy of this [ParticipantQuizProgress]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ParticipantQuizProgress copyWith({
    Object? id = _Undefined,
    int? quizId,
    int? roomId,
    int? participantId,
    int? currentQuestionIndex,
    Object? currentQuestionId = _Undefined,
    DateTime? questionStartedAt = const _is.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _is.$UndefinedDateTime(),
    bool? isCompleted,
    DateTime? completedAt = const _is.$UndefinedDateTime(),
  }) {
    return ParticipantQuizProgress(
      id: id is int? ? id : this.id,
      quizId: quizId ?? this.quizId,
      roomId: roomId ?? this.roomId,
      participantId: participantId ?? this.participantId,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      currentQuestionId: currentQuestionId is int?
          ? currentQuestionId
          : this.currentQuestionId,
      questionStartedAt: questionStartedAt is _is.UndefinedSentinel
          ? this.questionStartedAt
          : questionStartedAt,
      questionEndsAt: questionEndsAt is _is.UndefinedSentinel
          ? this.questionEndsAt
          : questionEndsAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt is _is.UndefinedSentinel
          ? this.completedAt
          : completedAt,
    );
  }
}

class ParticipantQuizProgressUpdateTable
    extends _is.UpdateTable<ParticipantQuizProgressTable> {
  ParticipantQuizProgressUpdateTable(super.table);

  _is.ColumnValue<int, int> quizId(int value) => _is.ColumnValue(
    table.quizId,
    value,
  );

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<int, int> participantId(int value) => _is.ColumnValue(
    table.participantId,
    value,
  );

  _is.ColumnValue<int, int> currentQuestionIndex(int value) => _is.ColumnValue(
    table.currentQuestionIndex,
    value,
  );

  _is.ColumnValue<int, int> currentQuestionId(int? value) => _is.ColumnValue(
    table.currentQuestionId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> questionStartedAt(DateTime? value) =>
      _is.ColumnValue(
        table.questionStartedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> questionEndsAt(DateTime? value) =>
      _is.ColumnValue(
        table.questionEndsAt,
        value,
      );

  _is.ColumnValue<bool, bool> isCompleted(bool value) => _is.ColumnValue(
    table.isCompleted,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> completedAt(DateTime? value) =>
      _is.ColumnValue(
        table.completedAt,
        value,
      );
}

class ParticipantQuizProgressTable extends _is.Table<int?> {
  ParticipantQuizProgressTable({super.tableRelation})
    : super(tableName: 'participant_quiz_progress') {
    updateTable = ParticipantQuizProgressUpdateTable(this);
    quizId = _is.ColumnInt(
      'quizId',
      this,
    );
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    participantId = _is.ColumnInt(
      'participantId',
      this,
    );
    currentQuestionIndex = _is.ColumnInt(
      'currentQuestionIndex',
      this,
    );
    currentQuestionId = _is.ColumnInt(
      'currentQuestionId',
      this,
    );
    questionStartedAt = _is.ColumnDateTime(
      'questionStartedAt',
      this,
    );
    questionEndsAt = _is.ColumnDateTime(
      'questionEndsAt',
      this,
    );
    isCompleted = _is.ColumnBool(
      'isCompleted',
      this,
    );
    completedAt = _is.ColumnDateTime(
      'completedAt',
      this,
    );
  }

  late final ParticipantQuizProgressUpdateTable updateTable;

  late final _is.ColumnInt quizId;

  late final _is.ColumnInt roomId;

  late final _is.ColumnInt participantId;

  late final _is.ColumnInt currentQuestionIndex;

  late final _is.ColumnInt currentQuestionId;

  late final _is.ColumnDateTime questionStartedAt;

  late final _is.ColumnDateTime questionEndsAt;

  late final _is.ColumnBool isCompleted;

  late final _is.ColumnDateTime completedAt;

  @override
  List<_is.Column> get columns => [
    id,
    quizId,
    roomId,
    participantId,
    currentQuestionIndex,
    currentQuestionId,
    questionStartedAt,
    questionEndsAt,
    isCompleted,
    completedAt,
  ];
}

class ParticipantQuizProgressInclude extends _is.IncludeObject {
  ParticipantQuizProgressInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ParticipantQuizProgress.t;
}

class ParticipantQuizProgressIncludeList extends _is.IncludeList {
  ParticipantQuizProgressIncludeList._({
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ParticipantQuizProgress.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ParticipantQuizProgress.t;
}

class ParticipantQuizProgressRepository {
  const ParticipantQuizProgressRepository._();

  /// Returns a list of [ParticipantQuizProgress]s matching the given query parameters.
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
  Future<List<ParticipantQuizProgress>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ParticipantQuizProgressTable>? orderBy,
    _is.OrderByListBuilder<ParticipantQuizProgressTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ParticipantQuizProgress>(
      where: where?.call(ParticipantQuizProgress.t),
      orderBy: orderBy?.call(ParticipantQuizProgress.t),
      orderByList: orderByList?.call(ParticipantQuizProgress.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ParticipantQuizProgress]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ParticipantQuizProgress.t`.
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
  _ida.Stream<List<ParticipantQuizProgress>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ParticipantQuizProgressTable>? orderBy,
    _is.OrderByListBuilder<ParticipantQuizProgressTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ParticipantQuizProgress>(
      where: where?.call(ParticipantQuizProgress.t),
      orderBy: orderBy?.call(ParticipantQuizProgress.t),
      orderByList: orderByList?.call(ParticipantQuizProgress.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ParticipantQuizProgress] matching the given query parameters.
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
  Future<ParticipantQuizProgress?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? where,
    int? offset,
    _is.OrderByBuilder<ParticipantQuizProgressTable>? orderBy,
    _is.OrderByListBuilder<ParticipantQuizProgressTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ParticipantQuizProgress>(
      where: where?.call(ParticipantQuizProgress.t),
      orderBy: orderBy?.call(ParticipantQuizProgress.t),
      orderByList: orderByList?.call(ParticipantQuizProgress.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ParticipantQuizProgress] by its [id] or null if no such row exists.
  Future<ParticipantQuizProgress?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ParticipantQuizProgress>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ParticipantQuizProgress]s in the list and returns the inserted rows.
  ///
  /// The returned [ParticipantQuizProgress]s will have their `id` fields set.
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
  Future<List<ParticipantQuizProgress>> insert(
    _is.DatabaseSession session,
    List<ParticipantQuizProgress> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ParticipantQuizProgress>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ParticipantQuizProgress] and returns the inserted row.
  ///
  /// The returned [ParticipantQuizProgress] will have its `id` field set.
  Future<ParticipantQuizProgress> insertRow(
    _is.DatabaseSession session,
    ParticipantQuizProgress row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ParticipantQuizProgress>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ParticipantQuizProgress]s in the list and returns the resulting rows.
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
  /// The returned [ParticipantQuizProgress]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ParticipantQuizProgress>> upsert(
    _is.DatabaseSession session,
    List<ParticipantQuizProgress> rows, {
    required _is.ColumnSelections<ParticipantQuizProgressTable> conflictColumns,
    _is.ColumnSelections<ParticipantQuizProgressTable>? updateColumns,
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ParticipantQuizProgress>(
      rows,
      conflictColumns: conflictColumns(ParticipantQuizProgress.t),
      updateColumns: updateColumns?.call(ParticipantQuizProgress.t),
      updateWhere: updateWhere?.call(ParticipantQuizProgress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ParticipantQuizProgress] and returns the resulting row.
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
  /// The returned [ParticipantQuizProgress] will have its `id` field set.
  Future<ParticipantQuizProgress?> upsertRow(
    _is.DatabaseSession session,
    ParticipantQuizProgress row, {
    required _is.ColumnSelections<ParticipantQuizProgressTable> conflictColumns,
    _is.ColumnSelections<ParticipantQuizProgressTable>? updateColumns,
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ParticipantQuizProgress>(
      row,
      conflictColumns: conflictColumns(ParticipantQuizProgress.t),
      updateColumns: updateColumns?.call(ParticipantQuizProgress.t),
      updateWhere: updateWhere?.call(ParticipantQuizProgress.t),
      transaction: transaction,
    );
  }

  /// Updates all [ParticipantQuizProgress]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ParticipantQuizProgress>> update(
    _is.DatabaseSession session,
    List<ParticipantQuizProgress> rows, {
    _is.ColumnSelections<ParticipantQuizProgressTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ParticipantQuizProgress>(
      rows,
      columns: columns?.call(ParticipantQuizProgress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ParticipantQuizProgress]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ParticipantQuizProgress> updateRow(
    _is.DatabaseSession session,
    ParticipantQuizProgress row, {
    _is.ColumnSelections<ParticipantQuizProgressTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ParticipantQuizProgress>(
      row,
      columns: columns?.call(ParticipantQuizProgress.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ParticipantQuizProgress] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ParticipantQuizProgress?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ParticipantQuizProgressUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ParticipantQuizProgress>(
      id,
      columnValues: columnValues(ParticipantQuizProgress.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ParticipantQuizProgress]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ParticipantQuizProgress>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ParticipantQuizProgressUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ParticipantQuizProgressTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ParticipantQuizProgressTable>? orderBy,
    _is.OrderByListBuilder<ParticipantQuizProgressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ParticipantQuizProgress>(
      columnValues: columnValues(ParticipantQuizProgress.t.updateTable),
      where: where(ParticipantQuizProgress.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ParticipantQuizProgress.t),
      orderByList: orderByList?.call(ParticipantQuizProgress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ParticipantQuizProgress]s in the list and returns the deleted rows.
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
  Future<List<ParticipantQuizProgress>> delete(
    _is.DatabaseSession session,
    List<ParticipantQuizProgress> rows, {
    _is.OrderByBuilder<ParticipantQuizProgressTable>? orderBy,
    _is.OrderByListBuilder<ParticipantQuizProgressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ParticipantQuizProgress>(
      rows,
      orderBy: orderBy?.call(ParticipantQuizProgress.t),
      orderByList: orderByList?.call(ParticipantQuizProgress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ParticipantQuizProgress].
  Future<ParticipantQuizProgress> deleteRow(
    _is.DatabaseSession session,
    ParticipantQuizProgress row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ParticipantQuizProgress>(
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
  Future<List<ParticipantQuizProgress>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ParticipantQuizProgressTable> where,
    _is.OrderByBuilder<ParticipantQuizProgressTable>? orderBy,
    _is.OrderByListBuilder<ParticipantQuizProgressTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ParticipantQuizProgress>(
      where: where(ParticipantQuizProgress.t),
      orderBy: orderBy?.call(ParticipantQuizProgress.t),
      orderByList: orderByList?.call(ParticipantQuizProgress.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ParticipantQuizProgressTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ParticipantQuizProgress>(
      where: where?.call(ParticipantQuizProgress.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ParticipantQuizProgress] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ParticipantQuizProgressTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ParticipantQuizProgress>(
      where: where(ParticipantQuizProgress.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

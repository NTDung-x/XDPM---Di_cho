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
import 'package:intelli_homemaker_server/src/generated/protocol.dart'
    as _i6dd99fd;
import 'package:serverpod/serverpod.dart' as _is;
import 'measuring_unit.dart' as _ildps4zx;

abstract class MeasuringUnit
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  MeasuringUnit._({
    this.id,
    required this.name,
    required this.largerunitId,
    this.largerunit,
    required this.lowerunitId,
    this.lowerunit,
    this.scalefactor,
    this.createdAt,
  });

  factory MeasuringUnit({
    _is.UuidValue? id,
    required String name,
    required _is.UuidValue largerunitId,
    _ildps4zx.MeasuringUnit? largerunit,
    required _is.UuidValue lowerunitId,
    _ildps4zx.MeasuringUnit? lowerunit,
    double? scalefactor,
    DateTime? createdAt,
  }) = _MeasuringUnitImpl;

  factory MeasuringUnit.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeasuringUnit(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      largerunitId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['largerunitId'],
      ),
      largerunit: jsonSerialization['largerunit'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_ildps4zx.MeasuringUnit>(
              jsonSerialization['largerunit'],
            ),
      lowerunitId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['lowerunitId'],
      ),
      lowerunit: jsonSerialization['lowerunit'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_ildps4zx.MeasuringUnit>(
              jsonSerialization['lowerunit'],
            ),
      scalefactor: (jsonSerialization['scalefactor'] as num?)?.toDouble(),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = MeasuringUnitTable();

  static const db = MeasuringUnitRepository._();

  @override
  _is.UuidValue? id;

  String name;

  _is.UuidValue largerunitId;

  _ildps4zx.MeasuringUnit? largerunit;

  _is.UuidValue lowerunitId;

  _ildps4zx.MeasuringUnit? lowerunit;

  double? scalefactor;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [MeasuringUnit]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MeasuringUnit copyWith({
    _is.UuidValue? id,
    String? name,
    _is.UuidValue? largerunitId,
    _ildps4zx.MeasuringUnit? largerunit,
    _is.UuidValue? lowerunitId,
    _ildps4zx.MeasuringUnit? lowerunit,
    double? scalefactor,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeasuringUnit',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'largerunitId': largerunitId.toJson(),
      if (largerunit != null) 'largerunit': largerunit?.toJson(),
      'lowerunitId': lowerunitId.toJson(),
      if (lowerunit != null) 'lowerunit': lowerunit?.toJson(),
      if (scalefactor != null) 'scalefactor': scalefactor,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeasuringUnit',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      'largerunitId': largerunitId.toJson(),
      if (largerunit != null) 'largerunit': largerunit?.toJsonForProtocol(),
      'lowerunitId': lowerunitId.toJson(),
      if (lowerunit != null) 'lowerunit': lowerunit?.toJsonForProtocol(),
      if (scalefactor != null) 'scalefactor': scalefactor,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static MeasuringUnitInclude include({
    _ildps4zx.MeasuringUnitInclude? largerunit,
    _ildps4zx.MeasuringUnitInclude? lowerunit,
  }) {
    return MeasuringUnitInclude._(
      largerunit: largerunit,
      lowerunit: lowerunit,
    );
  }

  static MeasuringUnitIncludeList includeList({
    _is.WhereExpressionBuilder<MeasuringUnitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MeasuringUnitTable>? orderBy,
    _is.OrderByListBuilder<MeasuringUnitTable>? orderByList,
    MeasuringUnitInclude? include,
  }) {
    return MeasuringUnitIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MeasuringUnit.t),
      orderByList: orderByList?.call(MeasuringUnit.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MeasuringUnitImpl extends MeasuringUnit {
  _MeasuringUnitImpl({
    _is.UuidValue? id,
    required String name,
    required _is.UuidValue largerunitId,
    _ildps4zx.MeasuringUnit? largerunit,
    required _is.UuidValue lowerunitId,
    _ildps4zx.MeasuringUnit? lowerunit,
    double? scalefactor,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         largerunitId: largerunitId,
         largerunit: largerunit,
         lowerunitId: lowerunitId,
         lowerunit: lowerunit,
         scalefactor: scalefactor,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MeasuringUnit]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MeasuringUnit copyWith({
    Object? id = _Undefined,
    String? name,
    _is.UuidValue? largerunitId,
    Object? largerunit = _Undefined,
    _is.UuidValue? lowerunitId,
    Object? lowerunit = _Undefined,
    Object? scalefactor = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return MeasuringUnit(
      id: id is _is.UuidValue? ? id : this.id,
      name: name ?? this.name,
      largerunitId: largerunitId ?? this.largerunitId,
      largerunit: largerunit is _ildps4zx.MeasuringUnit?
          ? largerunit
          : this.largerunit?.copyWith(),
      lowerunitId: lowerunitId ?? this.lowerunitId,
      lowerunit: lowerunit is _ildps4zx.MeasuringUnit?
          ? lowerunit
          : this.lowerunit?.copyWith(),
      scalefactor: scalefactor is double? ? scalefactor : this.scalefactor,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class MeasuringUnitUpdateTable extends _is.UpdateTable<MeasuringUnitTable> {
  MeasuringUnitUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> largerunitId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.largerunitId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> lowerunitId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.lowerunitId,
    value,
  );

  _is.ColumnValue<double, double> scalefactor(double? value) => _is.ColumnValue(
    table.scalefactor,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class MeasuringUnitTable extends _is.Table<_is.UuidValue?> {
  MeasuringUnitTable({super.tableRelation})
    : super(tableName: 'measuring_unit') {
    updateTable = MeasuringUnitUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    largerunitId = _is.ColumnUuid(
      'largerunitId',
      this,
    );
    lowerunitId = _is.ColumnUuid(
      'lowerunitId',
      this,
    );
    scalefactor = _is.ColumnDouble(
      'scalefactor',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final MeasuringUnitUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnUuid largerunitId;

  _ildps4zx.MeasuringUnitTable? _largerunit;

  late final _is.ColumnUuid lowerunitId;

  _ildps4zx.MeasuringUnitTable? _lowerunit;

  late final _is.ColumnDouble scalefactor;

  late final _is.ColumnDateTime createdAt;

  _ildps4zx.MeasuringUnitTable get largerunit {
    if (_largerunit != null) return _largerunit!;
    _largerunit = _is.createRelationTable(
      relationFieldName: 'largerunit',
      field: MeasuringUnit.t.largerunitId,
      foreignField: _ildps4zx.MeasuringUnit.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ildps4zx.MeasuringUnitTable(tableRelation: foreignTableRelation),
    );
    return _largerunit!;
  }

  _ildps4zx.MeasuringUnitTable get lowerunit {
    if (_lowerunit != null) return _lowerunit!;
    _lowerunit = _is.createRelationTable(
      relationFieldName: 'lowerunit',
      field: MeasuringUnit.t.lowerunitId,
      foreignField: _ildps4zx.MeasuringUnit.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ildps4zx.MeasuringUnitTable(tableRelation: foreignTableRelation),
    );
    return _lowerunit!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    name,
    largerunitId,
    lowerunitId,
    scalefactor,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'largerunit') {
      return largerunit;
    }
    if (relationField == 'lowerunit') {
      return lowerunit;
    }
    return null;
  }
}

class MeasuringUnitInclude extends _is.IncludeObject {
  MeasuringUnitInclude._({
    _ildps4zx.MeasuringUnitInclude? largerunit,
    _ildps4zx.MeasuringUnitInclude? lowerunit,
  }) {
    _largerunit = largerunit;
    _lowerunit = lowerunit;
  }

  _ildps4zx.MeasuringUnitInclude? _largerunit;

  _ildps4zx.MeasuringUnitInclude? _lowerunit;

  @override
  Map<String, _is.Include?> get includes => {
    'largerunit': _largerunit,
    'lowerunit': _lowerunit,
  };

  @override
  _is.Table<_is.UuidValue?> get table => MeasuringUnit.t;
}

class MeasuringUnitIncludeList extends _is.IncludeList {
  MeasuringUnitIncludeList._({
    _is.WhereExpressionBuilder<MeasuringUnitTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MeasuringUnit.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => MeasuringUnit.t;
}

class MeasuringUnitRepository {
  const MeasuringUnitRepository._();

  final attachRow = const MeasuringUnitAttachRowRepository._();

  /// Returns a list of [MeasuringUnit]s matching the given query parameters.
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
  Future<List<MeasuringUnit>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MeasuringUnitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MeasuringUnitTable>? orderBy,
    _is.OrderByListBuilder<MeasuringUnitTable>? orderByList,
    _is.Transaction? transaction,
    MeasuringUnitInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MeasuringUnit>(
      where: where?.call(MeasuringUnit.t),
      orderBy: orderBy?.call(MeasuringUnit.t),
      orderByList: orderByList?.call(MeasuringUnit.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [MeasuringUnit] matching the given query parameters.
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
  Future<MeasuringUnit?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MeasuringUnitTable>? where,
    int? offset,
    _is.OrderByBuilder<MeasuringUnitTable>? orderBy,
    _is.OrderByListBuilder<MeasuringUnitTable>? orderByList,
    _is.Transaction? transaction,
    MeasuringUnitInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MeasuringUnit>(
      where: where?.call(MeasuringUnit.t),
      orderBy: orderBy?.call(MeasuringUnit.t),
      orderByList: orderByList?.call(MeasuringUnit.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MeasuringUnit] by its [id] or null if no such row exists.
  Future<MeasuringUnit?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    MeasuringUnitInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MeasuringUnit>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MeasuringUnit]s in the list and returns the inserted rows.
  ///
  /// The returned [MeasuringUnit]s will have their `id` fields set.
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
  Future<List<MeasuringUnit>> insert(
    _is.DatabaseSession session,
    List<MeasuringUnit> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MeasuringUnit>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MeasuringUnit] and returns the inserted row.
  ///
  /// The returned [MeasuringUnit] will have its `id` field set.
  Future<MeasuringUnit> insertRow(
    _is.DatabaseSession session,
    MeasuringUnit row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MeasuringUnit>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MeasuringUnit]s in the list and returns the resulting rows.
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
  /// The returned [MeasuringUnit]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MeasuringUnit>> upsert(
    _is.DatabaseSession session,
    List<MeasuringUnit> rows, {
    required _is.ColumnSelections<MeasuringUnitTable> conflictColumns,
    _is.ColumnSelections<MeasuringUnitTable>? updateColumns,
    _is.WhereExpressionBuilder<MeasuringUnitTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MeasuringUnit>(
      rows,
      conflictColumns: conflictColumns(MeasuringUnit.t),
      updateColumns: updateColumns?.call(MeasuringUnit.t),
      updateWhere: updateWhere?.call(MeasuringUnit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MeasuringUnit] and returns the resulting row.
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
  /// The returned [MeasuringUnit] will have its `id` field set.
  Future<MeasuringUnit?> upsertRow(
    _is.DatabaseSession session,
    MeasuringUnit row, {
    required _is.ColumnSelections<MeasuringUnitTable> conflictColumns,
    _is.ColumnSelections<MeasuringUnitTable>? updateColumns,
    _is.WhereExpressionBuilder<MeasuringUnitTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MeasuringUnit>(
      row,
      conflictColumns: conflictColumns(MeasuringUnit.t),
      updateColumns: updateColumns?.call(MeasuringUnit.t),
      updateWhere: updateWhere?.call(MeasuringUnit.t),
      transaction: transaction,
    );
  }

  /// Updates all [MeasuringUnit]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MeasuringUnit>> update(
    _is.DatabaseSession session,
    List<MeasuringUnit> rows, {
    _is.ColumnSelections<MeasuringUnitTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MeasuringUnit>(
      rows,
      columns: columns?.call(MeasuringUnit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MeasuringUnit]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MeasuringUnit> updateRow(
    _is.DatabaseSession session,
    MeasuringUnit row, {
    _is.ColumnSelections<MeasuringUnitTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MeasuringUnit>(
      row,
      columns: columns?.call(MeasuringUnit.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MeasuringUnit] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MeasuringUnit?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<MeasuringUnitUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MeasuringUnit>(
      id,
      columnValues: columnValues(MeasuringUnit.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MeasuringUnit]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MeasuringUnit>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MeasuringUnitUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MeasuringUnitTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MeasuringUnitTable>? orderBy,
    _is.OrderByListBuilder<MeasuringUnitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MeasuringUnit>(
      columnValues: columnValues(MeasuringUnit.t.updateTable),
      where: where(MeasuringUnit.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MeasuringUnit.t),
      orderByList: orderByList?.call(MeasuringUnit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MeasuringUnit]s in the list and returns the deleted rows.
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
  Future<List<MeasuringUnit>> delete(
    _is.DatabaseSession session,
    List<MeasuringUnit> rows, {
    _is.OrderByBuilder<MeasuringUnitTable>? orderBy,
    _is.OrderByListBuilder<MeasuringUnitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MeasuringUnit>(
      rows,
      orderBy: orderBy?.call(MeasuringUnit.t),
      orderByList: orderByList?.call(MeasuringUnit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MeasuringUnit].
  Future<MeasuringUnit> deleteRow(
    _is.DatabaseSession session,
    MeasuringUnit row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MeasuringUnit>(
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
  Future<List<MeasuringUnit>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MeasuringUnitTable> where,
    _is.OrderByBuilder<MeasuringUnitTable>? orderBy,
    _is.OrderByListBuilder<MeasuringUnitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MeasuringUnit>(
      where: where(MeasuringUnit.t),
      orderBy: orderBy?.call(MeasuringUnit.t),
      orderByList: orderByList?.call(MeasuringUnit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MeasuringUnitTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MeasuringUnit>(
      where: where?.call(MeasuringUnit.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MeasuringUnit] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MeasuringUnitTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MeasuringUnit>(
      where: where(MeasuringUnit.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class MeasuringUnitAttachRowRepository {
  const MeasuringUnitAttachRowRepository._();

  /// Creates a relation between the given [MeasuringUnit] and [MeasuringUnit]
  /// by setting the [MeasuringUnit]'s foreign key `largerunitId` to refer to the [MeasuringUnit].
  Future<void> largerunit(
    _is.DatabaseSession session,
    MeasuringUnit measuringUnit,
    _ildps4zx.MeasuringUnit largerunit, {
    _is.Transaction? transaction,
  }) async {
    if (measuringUnit.id == null) {
      throw ArgumentError.notNull('measuringUnit.id');
    }
    if (largerunit.id == null) {
      throw ArgumentError.notNull('largerunit.id');
    }

    var $measuringUnit = measuringUnit.copyWith(largerunitId: largerunit.id);
    await session.db.updateRow<MeasuringUnit>(
      $measuringUnit,
      columns: [MeasuringUnit.t.largerunitId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [MeasuringUnit] and [MeasuringUnit]
  /// by setting the [MeasuringUnit]'s foreign key `lowerunitId` to refer to the [MeasuringUnit].
  Future<void> lowerunit(
    _is.DatabaseSession session,
    MeasuringUnit measuringUnit,
    _ildps4zx.MeasuringUnit lowerunit, {
    _is.Transaction? transaction,
  }) async {
    if (measuringUnit.id == null) {
      throw ArgumentError.notNull('measuringUnit.id');
    }
    if (lowerunit.id == null) {
      throw ArgumentError.notNull('lowerunit.id');
    }

    var $measuringUnit = measuringUnit.copyWith(lowerunitId: lowerunit.id);
    await session.db.updateRow<MeasuringUnit>(
      $measuringUnit,
      columns: [MeasuringUnit.t.lowerunitId],
      transaction: transaction,
    );
  }
}

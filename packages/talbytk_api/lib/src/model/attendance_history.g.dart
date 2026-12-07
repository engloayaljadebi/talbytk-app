// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_history.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceHistorySchemaVersionEnum
    _$attendanceHistorySchemaVersionEnum_number1 =
    const AttendanceHistorySchemaVersionEnum._('number1');

AttendanceHistorySchemaVersionEnum _$attendanceHistorySchemaVersionEnumValueOf(
    String name) {
  switch (name) {
    case 'number1':
      return _$attendanceHistorySchemaVersionEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceHistorySchemaVersionEnum>
    _$attendanceHistorySchemaVersionEnumValues = BuiltSet<
        AttendanceHistorySchemaVersionEnum>(const <AttendanceHistorySchemaVersionEnum>[
  _$attendanceHistorySchemaVersionEnum_number1,
]);

Serializer<AttendanceHistorySchemaVersionEnum>
    _$attendanceHistorySchemaVersionEnumSerializer =
    _$AttendanceHistorySchemaVersionEnumSerializer();

class _$AttendanceHistorySchemaVersionEnumSerializer
    implements PrimitiveSerializer<AttendanceHistorySchemaVersionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1': 1,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1: 'number1',
  };

  @override
  final Iterable<Type> types = const <Type>[AttendanceHistorySchemaVersionEnum];
  @override
  final String wireName = 'AttendanceHistorySchemaVersionEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceHistorySchemaVersionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceHistorySchemaVersionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceHistorySchemaVersionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceHistory extends AttendanceHistory {
  @override
  final AttendanceHistorySchemaVersionEnum schemaVersion;
  @override
  final bool complete;
  @override
  final String businessId;
  @override
  final String ownerUserId;
  @override
  final String generatedAt;
  @override
  final int recordCount;
  @override
  final BuiltList<AttendanceHistoryRecord> records;
  @override
  final String fromWorkDate;
  @override
  final String toWorkDate;

  factory _$AttendanceHistory(
          [void Function(AttendanceHistoryBuilder)? updates]) =>
      (AttendanceHistoryBuilder()..update(updates))._build();

  _$AttendanceHistory._(
      {required this.schemaVersion,
      required this.complete,
      required this.businessId,
      required this.ownerUserId,
      required this.generatedAt,
      required this.recordCount,
      required this.records,
      required this.fromWorkDate,
      required this.toWorkDate})
      : super._();
  @override
  AttendanceHistory rebuild(void Function(AttendanceHistoryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceHistoryBuilder toBuilder() =>
      AttendanceHistoryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceHistory &&
        schemaVersion == other.schemaVersion &&
        complete == other.complete &&
        businessId == other.businessId &&
        ownerUserId == other.ownerUserId &&
        generatedAt == other.generatedAt &&
        recordCount == other.recordCount &&
        records == other.records &&
        fromWorkDate == other.fromWorkDate &&
        toWorkDate == other.toWorkDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, schemaVersion.hashCode);
    _$hash = $jc(_$hash, complete.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, ownerUserId.hashCode);
    _$hash = $jc(_$hash, generatedAt.hashCode);
    _$hash = $jc(_$hash, recordCount.hashCode);
    _$hash = $jc(_$hash, records.hashCode);
    _$hash = $jc(_$hash, fromWorkDate.hashCode);
    _$hash = $jc(_$hash, toWorkDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceHistory')
          ..add('schemaVersion', schemaVersion)
          ..add('complete', complete)
          ..add('businessId', businessId)
          ..add('ownerUserId', ownerUserId)
          ..add('generatedAt', generatedAt)
          ..add('recordCount', recordCount)
          ..add('records', records)
          ..add('fromWorkDate', fromWorkDate)
          ..add('toWorkDate', toWorkDate))
        .toString();
  }
}

class AttendanceHistoryBuilder
    implements Builder<AttendanceHistory, AttendanceHistoryBuilder> {
  _$AttendanceHistory? _$v;

  AttendanceHistorySchemaVersionEnum? _schemaVersion;
  AttendanceHistorySchemaVersionEnum? get schemaVersion =>
      _$this._schemaVersion;
  set schemaVersion(AttendanceHistorySchemaVersionEnum? schemaVersion) =>
      _$this._schemaVersion = schemaVersion;

  bool? _complete;
  bool? get complete => _$this._complete;
  set complete(bool? complete) => _$this._complete = complete;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  String? _ownerUserId;
  String? get ownerUserId => _$this._ownerUserId;
  set ownerUserId(String? ownerUserId) => _$this._ownerUserId = ownerUserId;

  String? _generatedAt;
  String? get generatedAt => _$this._generatedAt;
  set generatedAt(String? generatedAt) => _$this._generatedAt = generatedAt;

  int? _recordCount;
  int? get recordCount => _$this._recordCount;
  set recordCount(int? recordCount) => _$this._recordCount = recordCount;

  ListBuilder<AttendanceHistoryRecord>? _records;
  ListBuilder<AttendanceHistoryRecord> get records =>
      _$this._records ??= ListBuilder<AttendanceHistoryRecord>();
  set records(ListBuilder<AttendanceHistoryRecord>? records) =>
      _$this._records = records;

  String? _fromWorkDate;
  String? get fromWorkDate => _$this._fromWorkDate;
  set fromWorkDate(String? fromWorkDate) => _$this._fromWorkDate = fromWorkDate;

  String? _toWorkDate;
  String? get toWorkDate => _$this._toWorkDate;
  set toWorkDate(String? toWorkDate) => _$this._toWorkDate = toWorkDate;

  AttendanceHistoryBuilder() {
    AttendanceHistory._defaults(this);
  }

  AttendanceHistoryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _schemaVersion = $v.schemaVersion;
      _complete = $v.complete;
      _businessId = $v.businessId;
      _ownerUserId = $v.ownerUserId;
      _generatedAt = $v.generatedAt;
      _recordCount = $v.recordCount;
      _records = $v.records.toBuilder();
      _fromWorkDate = $v.fromWorkDate;
      _toWorkDate = $v.toWorkDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceHistory other) {
    _$v = other as _$AttendanceHistory;
  }

  @override
  void update(void Function(AttendanceHistoryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceHistory build() => _build();

  _$AttendanceHistory _build() {
    _$AttendanceHistory _$result;
    try {
      _$result = _$v ??
          _$AttendanceHistory._(
            schemaVersion: BuiltValueNullFieldError.checkNotNull(
                schemaVersion, r'AttendanceHistory', 'schemaVersion'),
            complete: BuiltValueNullFieldError.checkNotNull(
                complete, r'AttendanceHistory', 'complete'),
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'AttendanceHistory', 'businessId'),
            ownerUserId: BuiltValueNullFieldError.checkNotNull(
                ownerUserId, r'AttendanceHistory', 'ownerUserId'),
            generatedAt: BuiltValueNullFieldError.checkNotNull(
                generatedAt, r'AttendanceHistory', 'generatedAt'),
            recordCount: BuiltValueNullFieldError.checkNotNull(
                recordCount, r'AttendanceHistory', 'recordCount'),
            records: records.build(),
            fromWorkDate: BuiltValueNullFieldError.checkNotNull(
                fromWorkDate, r'AttendanceHistory', 'fromWorkDate'),
            toWorkDate: BuiltValueNullFieldError.checkNotNull(
                toWorkDate, r'AttendanceHistory', 'toWorkDate'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'records';
        records.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AttendanceHistory', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

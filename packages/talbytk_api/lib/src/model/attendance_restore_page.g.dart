// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_restore_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceRestorePageSchemaVersionEnum
    _$attendanceRestorePageSchemaVersionEnum_number1 =
    const AttendanceRestorePageSchemaVersionEnum._('number1');

AttendanceRestorePageSchemaVersionEnum
    _$attendanceRestorePageSchemaVersionEnumValueOf(String name) {
  switch (name) {
    case 'number1':
      return _$attendanceRestorePageSchemaVersionEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestorePageSchemaVersionEnum>
    _$attendanceRestorePageSchemaVersionEnumValues = BuiltSet<
        AttendanceRestorePageSchemaVersionEnum>(const <AttendanceRestorePageSchemaVersionEnum>[
  _$attendanceRestorePageSchemaVersionEnum_number1,
]);

Serializer<AttendanceRestorePageSchemaVersionEnum>
    _$attendanceRestorePageSchemaVersionEnumSerializer =
    _$AttendanceRestorePageSchemaVersionEnumSerializer();

class _$AttendanceRestorePageSchemaVersionEnumSerializer
    implements PrimitiveSerializer<AttendanceRestorePageSchemaVersionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1': 1,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1: 'number1',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestorePageSchemaVersionEnum
  ];
  @override
  final String wireName = 'AttendanceRestorePageSchemaVersionEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceRestorePageSchemaVersionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestorePageSchemaVersionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestorePageSchemaVersionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestorePage extends AttendanceRestorePage {
  @override
  final AttendanceRestorePageSchemaVersionEnum schemaVersion;
  @override
  final bool complete;
  @override
  final String businessId;
  @override
  final String ownerUserId;
  @override
  final String generatedAt;
  @override
  final String? fromWorkDate;
  @override
  final String? toWorkDate;
  @override
  final int pageSize;
  @override
  final bool hasMore;
  @override
  final String? nextCursor;
  @override
  final BuiltList<AttendanceRestoreEvent> events;
  @override
  final BuiltList<AttendanceHistoryRecord> records;

  factory _$AttendanceRestorePage(
          [void Function(AttendanceRestorePageBuilder)? updates]) =>
      (AttendanceRestorePageBuilder()..update(updates))._build();

  _$AttendanceRestorePage._(
      {required this.schemaVersion,
      required this.complete,
      required this.businessId,
      required this.ownerUserId,
      required this.generatedAt,
      this.fromWorkDate,
      this.toWorkDate,
      required this.pageSize,
      required this.hasMore,
      this.nextCursor,
      required this.events,
      required this.records})
      : super._();
  @override
  AttendanceRestorePage rebuild(
          void Function(AttendanceRestorePageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceRestorePageBuilder toBuilder() =>
      AttendanceRestorePageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceRestorePage &&
        schemaVersion == other.schemaVersion &&
        complete == other.complete &&
        businessId == other.businessId &&
        ownerUserId == other.ownerUserId &&
        generatedAt == other.generatedAt &&
        fromWorkDate == other.fromWorkDate &&
        toWorkDate == other.toWorkDate &&
        pageSize == other.pageSize &&
        hasMore == other.hasMore &&
        nextCursor == other.nextCursor &&
        events == other.events &&
        records == other.records;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, schemaVersion.hashCode);
    _$hash = $jc(_$hash, complete.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, ownerUserId.hashCode);
    _$hash = $jc(_$hash, generatedAt.hashCode);
    _$hash = $jc(_$hash, fromWorkDate.hashCode);
    _$hash = $jc(_$hash, toWorkDate.hashCode);
    _$hash = $jc(_$hash, pageSize.hashCode);
    _$hash = $jc(_$hash, hasMore.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jc(_$hash, events.hashCode);
    _$hash = $jc(_$hash, records.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceRestorePage')
          ..add('schemaVersion', schemaVersion)
          ..add('complete', complete)
          ..add('businessId', businessId)
          ..add('ownerUserId', ownerUserId)
          ..add('generatedAt', generatedAt)
          ..add('fromWorkDate', fromWorkDate)
          ..add('toWorkDate', toWorkDate)
          ..add('pageSize', pageSize)
          ..add('hasMore', hasMore)
          ..add('nextCursor', nextCursor)
          ..add('events', events)
          ..add('records', records))
        .toString();
  }
}

class AttendanceRestorePageBuilder
    implements Builder<AttendanceRestorePage, AttendanceRestorePageBuilder> {
  _$AttendanceRestorePage? _$v;

  AttendanceRestorePageSchemaVersionEnum? _schemaVersion;
  AttendanceRestorePageSchemaVersionEnum? get schemaVersion =>
      _$this._schemaVersion;
  set schemaVersion(AttendanceRestorePageSchemaVersionEnum? schemaVersion) =>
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

  String? _fromWorkDate;
  String? get fromWorkDate => _$this._fromWorkDate;
  set fromWorkDate(String? fromWorkDate) => _$this._fromWorkDate = fromWorkDate;

  String? _toWorkDate;
  String? get toWorkDate => _$this._toWorkDate;
  set toWorkDate(String? toWorkDate) => _$this._toWorkDate = toWorkDate;

  int? _pageSize;
  int? get pageSize => _$this._pageSize;
  set pageSize(int? pageSize) => _$this._pageSize = pageSize;

  bool? _hasMore;
  bool? get hasMore => _$this._hasMore;
  set hasMore(bool? hasMore) => _$this._hasMore = hasMore;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  ListBuilder<AttendanceRestoreEvent>? _events;
  ListBuilder<AttendanceRestoreEvent> get events =>
      _$this._events ??= ListBuilder<AttendanceRestoreEvent>();
  set events(ListBuilder<AttendanceRestoreEvent>? events) =>
      _$this._events = events;

  ListBuilder<AttendanceHistoryRecord>? _records;
  ListBuilder<AttendanceHistoryRecord> get records =>
      _$this._records ??= ListBuilder<AttendanceHistoryRecord>();
  set records(ListBuilder<AttendanceHistoryRecord>? records) =>
      _$this._records = records;

  AttendanceRestorePageBuilder() {
    AttendanceRestorePage._defaults(this);
  }

  AttendanceRestorePageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _schemaVersion = $v.schemaVersion;
      _complete = $v.complete;
      _businessId = $v.businessId;
      _ownerUserId = $v.ownerUserId;
      _generatedAt = $v.generatedAt;
      _fromWorkDate = $v.fromWorkDate;
      _toWorkDate = $v.toWorkDate;
      _pageSize = $v.pageSize;
      _hasMore = $v.hasMore;
      _nextCursor = $v.nextCursor;
      _events = $v.events.toBuilder();
      _records = $v.records.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceRestorePage other) {
    _$v = other as _$AttendanceRestorePage;
  }

  @override
  void update(void Function(AttendanceRestorePageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceRestorePage build() => _build();

  _$AttendanceRestorePage _build() {
    _$AttendanceRestorePage _$result;
    try {
      _$result = _$v ??
          _$AttendanceRestorePage._(
            schemaVersion: BuiltValueNullFieldError.checkNotNull(
                schemaVersion, r'AttendanceRestorePage', 'schemaVersion'),
            complete: BuiltValueNullFieldError.checkNotNull(
                complete, r'AttendanceRestorePage', 'complete'),
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'AttendanceRestorePage', 'businessId'),
            ownerUserId: BuiltValueNullFieldError.checkNotNull(
                ownerUserId, r'AttendanceRestorePage', 'ownerUserId'),
            generatedAt: BuiltValueNullFieldError.checkNotNull(
                generatedAt, r'AttendanceRestorePage', 'generatedAt'),
            fromWorkDate: fromWorkDate,
            toWorkDate: toWorkDate,
            pageSize: BuiltValueNullFieldError.checkNotNull(
                pageSize, r'AttendanceRestorePage', 'pageSize'),
            hasMore: BuiltValueNullFieldError.checkNotNull(
                hasMore, r'AttendanceRestorePage', 'hasMore'),
            nextCursor: nextCursor,
            events: events.build(),
            records: records.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'events';
        events.build();
        _$failedField = 'records';
        records.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AttendanceRestorePage', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

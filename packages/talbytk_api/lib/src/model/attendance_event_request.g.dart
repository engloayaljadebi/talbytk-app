// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_event_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventRequestSchemaVersionEnum
    _$attendanceEventRequestSchemaVersionEnum_number1 =
    const AttendanceEventRequestSchemaVersionEnum._('number1');

AttendanceEventRequestSchemaVersionEnum
    _$attendanceEventRequestSchemaVersionEnumValueOf(String name) {
  switch (name) {
    case 'number1':
      return _$attendanceEventRequestSchemaVersionEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventRequestSchemaVersionEnum>
    _$attendanceEventRequestSchemaVersionEnumValues = BuiltSet<
        AttendanceEventRequestSchemaVersionEnum>(const <AttendanceEventRequestSchemaVersionEnum>[
  _$attendanceEventRequestSchemaVersionEnum_number1,
]);

const AttendanceEventRequestOperationEnum
    _$attendanceEventRequestOperationEnum_checkIn =
    const AttendanceEventRequestOperationEnum._('checkIn');
const AttendanceEventRequestOperationEnum
    _$attendanceEventRequestOperationEnum_checkOut =
    const AttendanceEventRequestOperationEnum._('checkOut');

AttendanceEventRequestOperationEnum
    _$attendanceEventRequestOperationEnumValueOf(String name) {
  switch (name) {
    case 'checkIn':
      return _$attendanceEventRequestOperationEnum_checkIn;
    case 'checkOut':
      return _$attendanceEventRequestOperationEnum_checkOut;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventRequestOperationEnum>
    _$attendanceEventRequestOperationEnumValues = BuiltSet<
        AttendanceEventRequestOperationEnum>(const <AttendanceEventRequestOperationEnum>[
  _$attendanceEventRequestOperationEnum_checkIn,
  _$attendanceEventRequestOperationEnum_checkOut,
]);

const AttendanceEventRequestSource_Enum
    _$attendanceEventRequestSourceEnum_kiosk =
    const AttendanceEventRequestSource_Enum._('kiosk');

AttendanceEventRequestSource_Enum _$attendanceEventRequestSourceEnumValueOf(
    String name) {
  switch (name) {
    case 'kiosk':
      return _$attendanceEventRequestSourceEnum_kiosk;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventRequestSource_Enum>
    _$attendanceEventRequestSourceEnumValues = BuiltSet<
        AttendanceEventRequestSource_Enum>(const <AttendanceEventRequestSource_Enum>[
  _$attendanceEventRequestSourceEnum_kiosk,
]);

Serializer<AttendanceEventRequestSchemaVersionEnum>
    _$attendanceEventRequestSchemaVersionEnumSerializer =
    _$AttendanceEventRequestSchemaVersionEnumSerializer();
Serializer<AttendanceEventRequestOperationEnum>
    _$attendanceEventRequestOperationEnumSerializer =
    _$AttendanceEventRequestOperationEnumSerializer();
Serializer<AttendanceEventRequestSource_Enum>
    _$attendanceEventRequestSourceEnumSerializer =
    _$AttendanceEventRequestSource_EnumSerializer();

class _$AttendanceEventRequestSchemaVersionEnumSerializer
    implements PrimitiveSerializer<AttendanceEventRequestSchemaVersionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1': 1,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1: 'number1',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventRequestSchemaVersionEnum
  ];
  @override
  final String wireName = 'AttendanceEventRequestSchemaVersionEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventRequestSchemaVersionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventRequestSchemaVersionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventRequestSchemaVersionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventRequestOperationEnumSerializer
    implements PrimitiveSerializer<AttendanceEventRequestOperationEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'checkIn': 'check_in',
    'checkOut': 'check_out',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'check_in': 'checkIn',
    'check_out': 'checkOut',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventRequestOperationEnum
  ];
  @override
  final String wireName = 'AttendanceEventRequestOperationEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceEventRequestOperationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventRequestOperationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventRequestOperationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventRequestSource_EnumSerializer
    implements PrimitiveSerializer<AttendanceEventRequestSource_Enum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'kiosk': 'kiosk',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'kiosk': 'kiosk',
  };

  @override
  final Iterable<Type> types = const <Type>[AttendanceEventRequestSource_Enum];
  @override
  final String wireName = 'AttendanceEventRequestSource_Enum';

  @override
  Object serialize(
          Serializers serializers, AttendanceEventRequestSource_Enum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventRequestSource_Enum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventRequestSource_Enum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventRequest extends AttendanceEventRequest {
  @override
  final AttendanceEventRequestSchemaVersionEnum schemaVersion;
  @override
  final String idempotencyKey;
  @override
  final String clientAttendanceId;
  @override
  final String businessMembershipId;
  @override
  final String businessLocationId;
  @override
  final String timezoneAtEvent;
  @override
  final String workDate;
  @override
  final AttendanceEventRequestOperationEnum operation;
  @override
  final String reportedAt;
  @override
  final AttendanceEventRequestSource_Enum source_;
  @override
  final bool requiresReview;

  factory _$AttendanceEventRequest(
          [void Function(AttendanceEventRequestBuilder)? updates]) =>
      (AttendanceEventRequestBuilder()..update(updates))._build();

  _$AttendanceEventRequest._(
      {required this.schemaVersion,
      required this.idempotencyKey,
      required this.clientAttendanceId,
      required this.businessMembershipId,
      required this.businessLocationId,
      required this.timezoneAtEvent,
      required this.workDate,
      required this.operation,
      required this.reportedAt,
      required this.source_,
      required this.requiresReview})
      : super._();
  @override
  AttendanceEventRequest rebuild(
          void Function(AttendanceEventRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventRequestBuilder toBuilder() =>
      AttendanceEventRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventRequest &&
        schemaVersion == other.schemaVersion &&
        idempotencyKey == other.idempotencyKey &&
        clientAttendanceId == other.clientAttendanceId &&
        businessMembershipId == other.businessMembershipId &&
        businessLocationId == other.businessLocationId &&
        timezoneAtEvent == other.timezoneAtEvent &&
        workDate == other.workDate &&
        operation == other.operation &&
        reportedAt == other.reportedAt &&
        source_ == other.source_ &&
        requiresReview == other.requiresReview;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, schemaVersion.hashCode);
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jc(_$hash, clientAttendanceId.hashCode);
    _$hash = $jc(_$hash, businessMembershipId.hashCode);
    _$hash = $jc(_$hash, businessLocationId.hashCode);
    _$hash = $jc(_$hash, timezoneAtEvent.hashCode);
    _$hash = $jc(_$hash, workDate.hashCode);
    _$hash = $jc(_$hash, operation.hashCode);
    _$hash = $jc(_$hash, reportedAt.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, requiresReview.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceEventRequest')
          ..add('schemaVersion', schemaVersion)
          ..add('idempotencyKey', idempotencyKey)
          ..add('clientAttendanceId', clientAttendanceId)
          ..add('businessMembershipId', businessMembershipId)
          ..add('businessLocationId', businessLocationId)
          ..add('timezoneAtEvent', timezoneAtEvent)
          ..add('workDate', workDate)
          ..add('operation', operation)
          ..add('reportedAt', reportedAt)
          ..add('source_', source_)
          ..add('requiresReview', requiresReview))
        .toString();
  }
}

class AttendanceEventRequestBuilder
    implements Builder<AttendanceEventRequest, AttendanceEventRequestBuilder> {
  _$AttendanceEventRequest? _$v;

  AttendanceEventRequestSchemaVersionEnum? _schemaVersion;
  AttendanceEventRequestSchemaVersionEnum? get schemaVersion =>
      _$this._schemaVersion;
  set schemaVersion(AttendanceEventRequestSchemaVersionEnum? schemaVersion) =>
      _$this._schemaVersion = schemaVersion;

  String? _idempotencyKey;
  String? get idempotencyKey => _$this._idempotencyKey;
  set idempotencyKey(String? idempotencyKey) =>
      _$this._idempotencyKey = idempotencyKey;

  String? _clientAttendanceId;
  String? get clientAttendanceId => _$this._clientAttendanceId;
  set clientAttendanceId(String? clientAttendanceId) =>
      _$this._clientAttendanceId = clientAttendanceId;

  String? _businessMembershipId;
  String? get businessMembershipId => _$this._businessMembershipId;
  set businessMembershipId(String? businessMembershipId) =>
      _$this._businessMembershipId = businessMembershipId;

  String? _businessLocationId;
  String? get businessLocationId => _$this._businessLocationId;
  set businessLocationId(String? businessLocationId) =>
      _$this._businessLocationId = businessLocationId;

  String? _timezoneAtEvent;
  String? get timezoneAtEvent => _$this._timezoneAtEvent;
  set timezoneAtEvent(String? timezoneAtEvent) =>
      _$this._timezoneAtEvent = timezoneAtEvent;

  String? _workDate;
  String? get workDate => _$this._workDate;
  set workDate(String? workDate) => _$this._workDate = workDate;

  AttendanceEventRequestOperationEnum? _operation;
  AttendanceEventRequestOperationEnum? get operation => _$this._operation;
  set operation(AttendanceEventRequestOperationEnum? operation) =>
      _$this._operation = operation;

  String? _reportedAt;
  String? get reportedAt => _$this._reportedAt;
  set reportedAt(String? reportedAt) => _$this._reportedAt = reportedAt;

  AttendanceEventRequestSource_Enum? _source_;
  AttendanceEventRequestSource_Enum? get source_ => _$this._source_;
  set source_(AttendanceEventRequestSource_Enum? source_) =>
      _$this._source_ = source_;

  bool? _requiresReview;
  bool? get requiresReview => _$this._requiresReview;
  set requiresReview(bool? requiresReview) =>
      _$this._requiresReview = requiresReview;

  AttendanceEventRequestBuilder() {
    AttendanceEventRequest._defaults(this);
  }

  AttendanceEventRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _schemaVersion = $v.schemaVersion;
      _idempotencyKey = $v.idempotencyKey;
      _clientAttendanceId = $v.clientAttendanceId;
      _businessMembershipId = $v.businessMembershipId;
      _businessLocationId = $v.businessLocationId;
      _timezoneAtEvent = $v.timezoneAtEvent;
      _workDate = $v.workDate;
      _operation = $v.operation;
      _reportedAt = $v.reportedAt;
      _source_ = $v.source_;
      _requiresReview = $v.requiresReview;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventRequest other) {
    _$v = other as _$AttendanceEventRequest;
  }

  @override
  void update(void Function(AttendanceEventRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventRequest build() => _build();

  _$AttendanceEventRequest _build() {
    final _$result = _$v ??
        _$AttendanceEventRequest._(
          schemaVersion: BuiltValueNullFieldError.checkNotNull(
              schemaVersion, r'AttendanceEventRequest', 'schemaVersion'),
          idempotencyKey: BuiltValueNullFieldError.checkNotNull(
              idempotencyKey, r'AttendanceEventRequest', 'idempotencyKey'),
          clientAttendanceId: BuiltValueNullFieldError.checkNotNull(
              clientAttendanceId,
              r'AttendanceEventRequest',
              'clientAttendanceId'),
          businessMembershipId: BuiltValueNullFieldError.checkNotNull(
              businessMembershipId,
              r'AttendanceEventRequest',
              'businessMembershipId'),
          businessLocationId: BuiltValueNullFieldError.checkNotNull(
              businessLocationId,
              r'AttendanceEventRequest',
              'businessLocationId'),
          timezoneAtEvent: BuiltValueNullFieldError.checkNotNull(
              timezoneAtEvent, r'AttendanceEventRequest', 'timezoneAtEvent'),
          workDate: BuiltValueNullFieldError.checkNotNull(
              workDate, r'AttendanceEventRequest', 'workDate'),
          operation: BuiltValueNullFieldError.checkNotNull(
              operation, r'AttendanceEventRequest', 'operation'),
          reportedAt: BuiltValueNullFieldError.checkNotNull(
              reportedAt, r'AttendanceEventRequest', 'reportedAt'),
          source_: BuiltValueNullFieldError.checkNotNull(
              source_, r'AttendanceEventRequest', 'source_'),
          requiresReview: BuiltValueNullFieldError.checkNotNull(
              requiresReview, r'AttendanceEventRequest', 'requiresReview'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

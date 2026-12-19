// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_restore_event.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceRestoreEventOperationEnum
    _$attendanceRestoreEventOperationEnum_checkIn =
    const AttendanceRestoreEventOperationEnum._('checkIn');
const AttendanceRestoreEventOperationEnum
    _$attendanceRestoreEventOperationEnum_checkOut =
    const AttendanceRestoreEventOperationEnum._('checkOut');

AttendanceRestoreEventOperationEnum
    _$attendanceRestoreEventOperationEnumValueOf(String name) {
  switch (name) {
    case 'checkIn':
      return _$attendanceRestoreEventOperationEnum_checkIn;
    case 'checkOut':
      return _$attendanceRestoreEventOperationEnum_checkOut;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestoreEventOperationEnum>
    _$attendanceRestoreEventOperationEnumValues = BuiltSet<
        AttendanceRestoreEventOperationEnum>(const <AttendanceRestoreEventOperationEnum>[
  _$attendanceRestoreEventOperationEnum_checkIn,
  _$attendanceRestoreEventOperationEnum_checkOut,
]);

const AttendanceRestoreEventSource_Enum
    _$attendanceRestoreEventSourceEnum_kiosk =
    const AttendanceRestoreEventSource_Enum._('kiosk');

AttendanceRestoreEventSource_Enum _$attendanceRestoreEventSourceEnumValueOf(
    String name) {
  switch (name) {
    case 'kiosk':
      return _$attendanceRestoreEventSourceEnum_kiosk;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestoreEventSource_Enum>
    _$attendanceRestoreEventSourceEnumValues = BuiltSet<
        AttendanceRestoreEventSource_Enum>(const <AttendanceRestoreEventSource_Enum>[
  _$attendanceRestoreEventSourceEnum_kiosk,
]);

Serializer<AttendanceRestoreEventOperationEnum>
    _$attendanceRestoreEventOperationEnumSerializer =
    _$AttendanceRestoreEventOperationEnumSerializer();
Serializer<AttendanceRestoreEventSource_Enum>
    _$attendanceRestoreEventSourceEnumSerializer =
    _$AttendanceRestoreEventSource_EnumSerializer();

class _$AttendanceRestoreEventOperationEnumSerializer
    implements PrimitiveSerializer<AttendanceRestoreEventOperationEnum> {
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
    AttendanceRestoreEventOperationEnum
  ];
  @override
  final String wireName = 'AttendanceRestoreEventOperationEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceRestoreEventOperationEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestoreEventOperationEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestoreEventOperationEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestoreEventSource_EnumSerializer
    implements PrimitiveSerializer<AttendanceRestoreEventSource_Enum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'kiosk': 'kiosk',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'kiosk': 'kiosk',
  };

  @override
  final Iterable<Type> types = const <Type>[AttendanceRestoreEventSource_Enum];
  @override
  final String wireName = 'AttendanceRestoreEventSource_Enum';

  @override
  Object serialize(
          Serializers serializers, AttendanceRestoreEventSource_Enum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestoreEventSource_Enum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestoreEventSource_Enum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestoreEvent extends AttendanceRestoreEvent {
  @override
  final int sequence;
  @override
  final String serverEventId;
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
  final AttendanceRestoreEventOperationEnum operation;
  @override
  final String reportedAt;
  @override
  final AttendanceRestoreEventSource_Enum source_;
  @override
  final String payloadSha256;
  @override
  final int acceptedVersion;
  @override
  final String acceptedAt;
  @override
  final String? serverAttendanceIdAtAccept;
  @override
  final String? attendanceRecordId;

  factory _$AttendanceRestoreEvent(
          [void Function(AttendanceRestoreEventBuilder)? updates]) =>
      (AttendanceRestoreEventBuilder()..update(updates))._build();

  _$AttendanceRestoreEvent._(
      {required this.sequence,
      required this.serverEventId,
      required this.idempotencyKey,
      required this.clientAttendanceId,
      required this.businessMembershipId,
      required this.businessLocationId,
      required this.timezoneAtEvent,
      required this.workDate,
      required this.operation,
      required this.reportedAt,
      required this.source_,
      required this.payloadSha256,
      required this.acceptedVersion,
      required this.acceptedAt,
      this.serverAttendanceIdAtAccept,
      this.attendanceRecordId})
      : super._();
  @override
  AttendanceRestoreEvent rebuild(
          void Function(AttendanceRestoreEventBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceRestoreEventBuilder toBuilder() =>
      AttendanceRestoreEventBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceRestoreEvent &&
        sequence == other.sequence &&
        serverEventId == other.serverEventId &&
        idempotencyKey == other.idempotencyKey &&
        clientAttendanceId == other.clientAttendanceId &&
        businessMembershipId == other.businessMembershipId &&
        businessLocationId == other.businessLocationId &&
        timezoneAtEvent == other.timezoneAtEvent &&
        workDate == other.workDate &&
        operation == other.operation &&
        reportedAt == other.reportedAt &&
        source_ == other.source_ &&
        payloadSha256 == other.payloadSha256 &&
        acceptedVersion == other.acceptedVersion &&
        acceptedAt == other.acceptedAt &&
        serverAttendanceIdAtAccept == other.serverAttendanceIdAtAccept &&
        attendanceRecordId == other.attendanceRecordId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, sequence.hashCode);
    _$hash = $jc(_$hash, serverEventId.hashCode);
    _$hash = $jc(_$hash, idempotencyKey.hashCode);
    _$hash = $jc(_$hash, clientAttendanceId.hashCode);
    _$hash = $jc(_$hash, businessMembershipId.hashCode);
    _$hash = $jc(_$hash, businessLocationId.hashCode);
    _$hash = $jc(_$hash, timezoneAtEvent.hashCode);
    _$hash = $jc(_$hash, workDate.hashCode);
    _$hash = $jc(_$hash, operation.hashCode);
    _$hash = $jc(_$hash, reportedAt.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, payloadSha256.hashCode);
    _$hash = $jc(_$hash, acceptedVersion.hashCode);
    _$hash = $jc(_$hash, acceptedAt.hashCode);
    _$hash = $jc(_$hash, serverAttendanceIdAtAccept.hashCode);
    _$hash = $jc(_$hash, attendanceRecordId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceRestoreEvent')
          ..add('sequence', sequence)
          ..add('serverEventId', serverEventId)
          ..add('idempotencyKey', idempotencyKey)
          ..add('clientAttendanceId', clientAttendanceId)
          ..add('businessMembershipId', businessMembershipId)
          ..add('businessLocationId', businessLocationId)
          ..add('timezoneAtEvent', timezoneAtEvent)
          ..add('workDate', workDate)
          ..add('operation', operation)
          ..add('reportedAt', reportedAt)
          ..add('source_', source_)
          ..add('payloadSha256', payloadSha256)
          ..add('acceptedVersion', acceptedVersion)
          ..add('acceptedAt', acceptedAt)
          ..add('serverAttendanceIdAtAccept', serverAttendanceIdAtAccept)
          ..add('attendanceRecordId', attendanceRecordId))
        .toString();
  }
}

class AttendanceRestoreEventBuilder
    implements Builder<AttendanceRestoreEvent, AttendanceRestoreEventBuilder> {
  _$AttendanceRestoreEvent? _$v;

  int? _sequence;
  int? get sequence => _$this._sequence;
  set sequence(int? sequence) => _$this._sequence = sequence;

  String? _serverEventId;
  String? get serverEventId => _$this._serverEventId;
  set serverEventId(String? serverEventId) =>
      _$this._serverEventId = serverEventId;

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

  AttendanceRestoreEventOperationEnum? _operation;
  AttendanceRestoreEventOperationEnum? get operation => _$this._operation;
  set operation(AttendanceRestoreEventOperationEnum? operation) =>
      _$this._operation = operation;

  String? _reportedAt;
  String? get reportedAt => _$this._reportedAt;
  set reportedAt(String? reportedAt) => _$this._reportedAt = reportedAt;

  AttendanceRestoreEventSource_Enum? _source_;
  AttendanceRestoreEventSource_Enum? get source_ => _$this._source_;
  set source_(AttendanceRestoreEventSource_Enum? source_) =>
      _$this._source_ = source_;

  String? _payloadSha256;
  String? get payloadSha256 => _$this._payloadSha256;
  set payloadSha256(String? payloadSha256) =>
      _$this._payloadSha256 = payloadSha256;

  int? _acceptedVersion;
  int? get acceptedVersion => _$this._acceptedVersion;
  set acceptedVersion(int? acceptedVersion) =>
      _$this._acceptedVersion = acceptedVersion;

  String? _acceptedAt;
  String? get acceptedAt => _$this._acceptedAt;
  set acceptedAt(String? acceptedAt) => _$this._acceptedAt = acceptedAt;

  String? _serverAttendanceIdAtAccept;
  String? get serverAttendanceIdAtAccept => _$this._serverAttendanceIdAtAccept;
  set serverAttendanceIdAtAccept(String? serverAttendanceIdAtAccept) =>
      _$this._serverAttendanceIdAtAccept = serverAttendanceIdAtAccept;

  String? _attendanceRecordId;
  String? get attendanceRecordId => _$this._attendanceRecordId;
  set attendanceRecordId(String? attendanceRecordId) =>
      _$this._attendanceRecordId = attendanceRecordId;

  AttendanceRestoreEventBuilder() {
    AttendanceRestoreEvent._defaults(this);
  }

  AttendanceRestoreEventBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _sequence = $v.sequence;
      _serverEventId = $v.serverEventId;
      _idempotencyKey = $v.idempotencyKey;
      _clientAttendanceId = $v.clientAttendanceId;
      _businessMembershipId = $v.businessMembershipId;
      _businessLocationId = $v.businessLocationId;
      _timezoneAtEvent = $v.timezoneAtEvent;
      _workDate = $v.workDate;
      _operation = $v.operation;
      _reportedAt = $v.reportedAt;
      _source_ = $v.source_;
      _payloadSha256 = $v.payloadSha256;
      _acceptedVersion = $v.acceptedVersion;
      _acceptedAt = $v.acceptedAt;
      _serverAttendanceIdAtAccept = $v.serverAttendanceIdAtAccept;
      _attendanceRecordId = $v.attendanceRecordId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceRestoreEvent other) {
    _$v = other as _$AttendanceRestoreEvent;
  }

  @override
  void update(void Function(AttendanceRestoreEventBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceRestoreEvent build() => _build();

  _$AttendanceRestoreEvent _build() {
    final _$result = _$v ??
        _$AttendanceRestoreEvent._(
          sequence: BuiltValueNullFieldError.checkNotNull(
              sequence, r'AttendanceRestoreEvent', 'sequence'),
          serverEventId: BuiltValueNullFieldError.checkNotNull(
              serverEventId, r'AttendanceRestoreEvent', 'serverEventId'),
          idempotencyKey: BuiltValueNullFieldError.checkNotNull(
              idempotencyKey, r'AttendanceRestoreEvent', 'idempotencyKey'),
          clientAttendanceId: BuiltValueNullFieldError.checkNotNull(
              clientAttendanceId,
              r'AttendanceRestoreEvent',
              'clientAttendanceId'),
          businessMembershipId: BuiltValueNullFieldError.checkNotNull(
              businessMembershipId,
              r'AttendanceRestoreEvent',
              'businessMembershipId'),
          businessLocationId: BuiltValueNullFieldError.checkNotNull(
              businessLocationId,
              r'AttendanceRestoreEvent',
              'businessLocationId'),
          timezoneAtEvent: BuiltValueNullFieldError.checkNotNull(
              timezoneAtEvent, r'AttendanceRestoreEvent', 'timezoneAtEvent'),
          workDate: BuiltValueNullFieldError.checkNotNull(
              workDate, r'AttendanceRestoreEvent', 'workDate'),
          operation: BuiltValueNullFieldError.checkNotNull(
              operation, r'AttendanceRestoreEvent', 'operation'),
          reportedAt: BuiltValueNullFieldError.checkNotNull(
              reportedAt, r'AttendanceRestoreEvent', 'reportedAt'),
          source_: BuiltValueNullFieldError.checkNotNull(
              source_, r'AttendanceRestoreEvent', 'source_'),
          payloadSha256: BuiltValueNullFieldError.checkNotNull(
              payloadSha256, r'AttendanceRestoreEvent', 'payloadSha256'),
          acceptedVersion: BuiltValueNullFieldError.checkNotNull(
              acceptedVersion, r'AttendanceRestoreEvent', 'acceptedVersion'),
          acceptedAt: BuiltValueNullFieldError.checkNotNull(
              acceptedAt, r'AttendanceRestoreEvent', 'acceptedAt'),
          serverAttendanceIdAtAccept: serverAttendanceIdAtAccept,
          attendanceRecordId: attendanceRecordId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

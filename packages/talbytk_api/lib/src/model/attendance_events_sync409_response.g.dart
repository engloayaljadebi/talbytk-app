// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_events_sync409_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventsSync409ResponseCodeEnum
    _$attendanceEventsSync409ResponseCodeEnum_checkInDependencyRequired =
    const AttendanceEventsSync409ResponseCodeEnum._(
        'checkInDependencyRequired');
const AttendanceEventsSync409ResponseCodeEnum
    _$attendanceEventsSync409ResponseCodeEnum_idempotencyConflict =
    const AttendanceEventsSync409ResponseCodeEnum._('idempotencyConflict');
const AttendanceEventsSync409ResponseCodeEnum
    _$attendanceEventsSync409ResponseCodeEnum_attendanceAlreadyExists =
    const AttendanceEventsSync409ResponseCodeEnum._('attendanceAlreadyExists');
const AttendanceEventsSync409ResponseCodeEnum
    _$attendanceEventsSync409ResponseCodeEnum_attendancePeriodOpen =
    const AttendanceEventsSync409ResponseCodeEnum._('attendancePeriodOpen');
const AttendanceEventsSync409ResponseCodeEnum
    _$attendanceEventsSync409ResponseCodeEnum_staleAttendanceVersion =
    const AttendanceEventsSync409ResponseCodeEnum._('staleAttendanceVersion');
const AttendanceEventsSync409ResponseCodeEnum
    _$attendanceEventsSync409ResponseCodeEnum_attendanceConflict =
    const AttendanceEventsSync409ResponseCodeEnum._('attendanceConflict');

AttendanceEventsSync409ResponseCodeEnum
    _$attendanceEventsSync409ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'checkInDependencyRequired':
      return _$attendanceEventsSync409ResponseCodeEnum_checkInDependencyRequired;
    case 'idempotencyConflict':
      return _$attendanceEventsSync409ResponseCodeEnum_idempotencyConflict;
    case 'attendanceAlreadyExists':
      return _$attendanceEventsSync409ResponseCodeEnum_attendanceAlreadyExists;
    case 'attendancePeriodOpen':
      return _$attendanceEventsSync409ResponseCodeEnum_attendancePeriodOpen;
    case 'staleAttendanceVersion':
      return _$attendanceEventsSync409ResponseCodeEnum_staleAttendanceVersion;
    case 'attendanceConflict':
      return _$attendanceEventsSync409ResponseCodeEnum_attendanceConflict;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync409ResponseCodeEnum>
    _$attendanceEventsSync409ResponseCodeEnumValues = BuiltSet<
        AttendanceEventsSync409ResponseCodeEnum>(const <AttendanceEventsSync409ResponseCodeEnum>[
  _$attendanceEventsSync409ResponseCodeEnum_checkInDependencyRequired,
  _$attendanceEventsSync409ResponseCodeEnum_idempotencyConflict,
  _$attendanceEventsSync409ResponseCodeEnum_attendanceAlreadyExists,
  _$attendanceEventsSync409ResponseCodeEnum_attendancePeriodOpen,
  _$attendanceEventsSync409ResponseCodeEnum_staleAttendanceVersion,
  _$attendanceEventsSync409ResponseCodeEnum_attendanceConflict,
]);

const AttendanceEventsSync409ResponseMessageEnum
    _$attendanceEventsSync409ResponseMessageEnum_attendanceConflictOrOperationNotPermittedPeriod =
    const AttendanceEventsSync409ResponseMessageEnum._(
        'attendanceConflictOrOperationNotPermittedPeriod');

AttendanceEventsSync409ResponseMessageEnum
    _$attendanceEventsSync409ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceConflictOrOperationNotPermittedPeriod':
      return _$attendanceEventsSync409ResponseMessageEnum_attendanceConflictOrOperationNotPermittedPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync409ResponseMessageEnum>
    _$attendanceEventsSync409ResponseMessageEnumValues = BuiltSet<
        AttendanceEventsSync409ResponseMessageEnum>(const <AttendanceEventsSync409ResponseMessageEnum>[
  _$attendanceEventsSync409ResponseMessageEnum_attendanceConflictOrOperationNotPermittedPeriod,
]);

Serializer<AttendanceEventsSync409ResponseCodeEnum>
    _$attendanceEventsSync409ResponseCodeEnumSerializer =
    _$AttendanceEventsSync409ResponseCodeEnumSerializer();
Serializer<AttendanceEventsSync409ResponseMessageEnum>
    _$attendanceEventsSync409ResponseMessageEnumSerializer =
    _$AttendanceEventsSync409ResponseMessageEnumSerializer();

class _$AttendanceEventsSync409ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync409ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'checkInDependencyRequired': 'check_in_dependency_required',
    'idempotencyConflict': 'idempotency_conflict',
    'attendanceAlreadyExists': 'attendance_already_exists',
    'attendancePeriodOpen': 'attendance_period_open',
    'staleAttendanceVersion': 'stale_attendance_version',
    'attendanceConflict': 'attendance_conflict',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'check_in_dependency_required': 'checkInDependencyRequired',
    'idempotency_conflict': 'idempotencyConflict',
    'attendance_already_exists': 'attendanceAlreadyExists',
    'attendance_period_open': 'attendancePeriodOpen',
    'stale_attendance_version': 'staleAttendanceVersion',
    'attendance_conflict': 'attendanceConflict',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync409ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync409ResponseCodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync409ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync409ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync409ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync409ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync409ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceConflictOrOperationNotPermittedPeriod':
        'Attendance conflict or operation not permitted.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance conflict or operation not permitted.':
        'attendanceConflictOrOperationNotPermittedPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync409ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync409ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync409ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync409ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync409ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync409Response
    extends AttendanceEventsSync409Response {
  @override
  final AttendanceEventsSync409ResponseCodeEnum code;
  @override
  final AttendanceEventsSync409ResponseMessageEnum message;

  factory _$AttendanceEventsSync409Response(
          [void Function(AttendanceEventsSync409ResponseBuilder)? updates]) =>
      (AttendanceEventsSync409ResponseBuilder()..update(updates))._build();

  _$AttendanceEventsSync409Response._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceEventsSync409Response rebuild(
          void Function(AttendanceEventsSync409ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventsSync409ResponseBuilder toBuilder() =>
      AttendanceEventsSync409ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventsSync409Response &&
        code == other.code &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceEventsSync409Response')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceEventsSync409ResponseBuilder
    implements
        Builder<AttendanceEventsSync409Response,
            AttendanceEventsSync409ResponseBuilder> {
  _$AttendanceEventsSync409Response? _$v;

  AttendanceEventsSync409ResponseCodeEnum? _code;
  AttendanceEventsSync409ResponseCodeEnum? get code => _$this._code;
  set code(AttendanceEventsSync409ResponseCodeEnum? code) =>
      _$this._code = code;

  AttendanceEventsSync409ResponseMessageEnum? _message;
  AttendanceEventsSync409ResponseMessageEnum? get message => _$this._message;
  set message(AttendanceEventsSync409ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceEventsSync409ResponseBuilder() {
    AttendanceEventsSync409Response._defaults(this);
  }

  AttendanceEventsSync409ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventsSync409Response other) {
    _$v = other as _$AttendanceEventsSync409Response;
  }

  @override
  void update(void Function(AttendanceEventsSync409ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventsSync409Response build() => _build();

  _$AttendanceEventsSync409Response _build() {
    final _$result = _$v ??
        _$AttendanceEventsSync409Response._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceEventsSync409Response', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceEventsSync409Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

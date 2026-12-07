// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_events_sync403_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventsSync403ResponseCodeEnum
    _$attendanceEventsSync403ResponseCodeEnum_attendanceForbidden =
    const AttendanceEventsSync403ResponseCodeEnum._('attendanceForbidden');

AttendanceEventsSync403ResponseCodeEnum
    _$attendanceEventsSync403ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceForbidden':
      return _$attendanceEventsSync403ResponseCodeEnum_attendanceForbidden;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync403ResponseCodeEnum>
    _$attendanceEventsSync403ResponseCodeEnumValues = BuiltSet<
        AttendanceEventsSync403ResponseCodeEnum>(const <AttendanceEventsSync403ResponseCodeEnum>[
  _$attendanceEventsSync403ResponseCodeEnum_attendanceForbidden,
]);

const AttendanceEventsSync403ResponseMessageEnum
    _$attendanceEventsSync403ResponseMessageEnum_attendanceAccessDeniedPeriod =
    const AttendanceEventsSync403ResponseMessageEnum._(
        'attendanceAccessDeniedPeriod');

AttendanceEventsSync403ResponseMessageEnum
    _$attendanceEventsSync403ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceAccessDeniedPeriod':
      return _$attendanceEventsSync403ResponseMessageEnum_attendanceAccessDeniedPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync403ResponseMessageEnum>
    _$attendanceEventsSync403ResponseMessageEnumValues = BuiltSet<
        AttendanceEventsSync403ResponseMessageEnum>(const <AttendanceEventsSync403ResponseMessageEnum>[
  _$attendanceEventsSync403ResponseMessageEnum_attendanceAccessDeniedPeriod,
]);

Serializer<AttendanceEventsSync403ResponseCodeEnum>
    _$attendanceEventsSync403ResponseCodeEnumSerializer =
    _$AttendanceEventsSync403ResponseCodeEnumSerializer();
Serializer<AttendanceEventsSync403ResponseMessageEnum>
    _$attendanceEventsSync403ResponseMessageEnumSerializer =
    _$AttendanceEventsSync403ResponseMessageEnumSerializer();

class _$AttendanceEventsSync403ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync403ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceForbidden': 'attendance_forbidden',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_forbidden': 'attendanceForbidden',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync403ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync403ResponseCodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync403ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync403ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync403ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync403ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync403ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceAccessDeniedPeriod': 'Attendance access denied.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance access denied.': 'attendanceAccessDeniedPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync403ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync403ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync403ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync403ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync403ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync403Response
    extends AttendanceEventsSync403Response {
  @override
  final AttendanceEventsSync403ResponseCodeEnum code;
  @override
  final AttendanceEventsSync403ResponseMessageEnum message;

  factory _$AttendanceEventsSync403Response(
          [void Function(AttendanceEventsSync403ResponseBuilder)? updates]) =>
      (AttendanceEventsSync403ResponseBuilder()..update(updates))._build();

  _$AttendanceEventsSync403Response._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceEventsSync403Response rebuild(
          void Function(AttendanceEventsSync403ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventsSync403ResponseBuilder toBuilder() =>
      AttendanceEventsSync403ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventsSync403Response &&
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
    return (newBuiltValueToStringHelper(r'AttendanceEventsSync403Response')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceEventsSync403ResponseBuilder
    implements
        Builder<AttendanceEventsSync403Response,
            AttendanceEventsSync403ResponseBuilder> {
  _$AttendanceEventsSync403Response? _$v;

  AttendanceEventsSync403ResponseCodeEnum? _code;
  AttendanceEventsSync403ResponseCodeEnum? get code => _$this._code;
  set code(AttendanceEventsSync403ResponseCodeEnum? code) =>
      _$this._code = code;

  AttendanceEventsSync403ResponseMessageEnum? _message;
  AttendanceEventsSync403ResponseMessageEnum? get message => _$this._message;
  set message(AttendanceEventsSync403ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceEventsSync403ResponseBuilder() {
    AttendanceEventsSync403Response._defaults(this);
  }

  AttendanceEventsSync403ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventsSync403Response other) {
    _$v = other as _$AttendanceEventsSync403Response;
  }

  @override
  void update(void Function(AttendanceEventsSync403ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventsSync403Response build() => _build();

  _$AttendanceEventsSync403Response _build() {
    final _$result = _$v ??
        _$AttendanceEventsSync403Response._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceEventsSync403Response', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceEventsSync403Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

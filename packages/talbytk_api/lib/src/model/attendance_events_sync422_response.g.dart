// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_events_sync422_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventsSync422ResponseCodeEnum
    _$attendanceEventsSync422ResponseCodeEnum_invalidAttendanceRequest =
    const AttendanceEventsSync422ResponseCodeEnum._('invalidAttendanceRequest');

AttendanceEventsSync422ResponseCodeEnum
    _$attendanceEventsSync422ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'invalidAttendanceRequest':
      return _$attendanceEventsSync422ResponseCodeEnum_invalidAttendanceRequest;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync422ResponseCodeEnum>
    _$attendanceEventsSync422ResponseCodeEnumValues = BuiltSet<
        AttendanceEventsSync422ResponseCodeEnum>(const <AttendanceEventsSync422ResponseCodeEnum>[
  _$attendanceEventsSync422ResponseCodeEnum_invalidAttendanceRequest,
]);

const AttendanceEventsSync422ResponseMessageEnum
    _$attendanceEventsSync422ResponseMessageEnum_invalidAttendanceDataPeriod =
    const AttendanceEventsSync422ResponseMessageEnum._(
        'invalidAttendanceDataPeriod');

AttendanceEventsSync422ResponseMessageEnum
    _$attendanceEventsSync422ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'invalidAttendanceDataPeriod':
      return _$attendanceEventsSync422ResponseMessageEnum_invalidAttendanceDataPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync422ResponseMessageEnum>
    _$attendanceEventsSync422ResponseMessageEnumValues = BuiltSet<
        AttendanceEventsSync422ResponseMessageEnum>(const <AttendanceEventsSync422ResponseMessageEnum>[
  _$attendanceEventsSync422ResponseMessageEnum_invalidAttendanceDataPeriod,
]);

Serializer<AttendanceEventsSync422ResponseCodeEnum>
    _$attendanceEventsSync422ResponseCodeEnumSerializer =
    _$AttendanceEventsSync422ResponseCodeEnumSerializer();
Serializer<AttendanceEventsSync422ResponseMessageEnum>
    _$attendanceEventsSync422ResponseMessageEnumSerializer =
    _$AttendanceEventsSync422ResponseMessageEnumSerializer();

class _$AttendanceEventsSync422ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync422ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidAttendanceRequest': 'invalid_attendance_request',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'invalid_attendance_request': 'invalidAttendanceRequest',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync422ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync422ResponseCodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync422ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync422ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync422ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync422ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync422ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidAttendanceDataPeriod': 'Invalid attendance data.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Invalid attendance data.': 'invalidAttendanceDataPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync422ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync422ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync422ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync422ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync422ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync422Response
    extends AttendanceEventsSync422Response {
  @override
  final AttendanceEventsSync422ResponseCodeEnum code;
  @override
  final AttendanceEventsSync422ResponseMessageEnum message;

  factory _$AttendanceEventsSync422Response(
          [void Function(AttendanceEventsSync422ResponseBuilder)? updates]) =>
      (AttendanceEventsSync422ResponseBuilder()..update(updates))._build();

  _$AttendanceEventsSync422Response._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceEventsSync422Response rebuild(
          void Function(AttendanceEventsSync422ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventsSync422ResponseBuilder toBuilder() =>
      AttendanceEventsSync422ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventsSync422Response &&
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
    return (newBuiltValueToStringHelper(r'AttendanceEventsSync422Response')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceEventsSync422ResponseBuilder
    implements
        Builder<AttendanceEventsSync422Response,
            AttendanceEventsSync422ResponseBuilder> {
  _$AttendanceEventsSync422Response? _$v;

  AttendanceEventsSync422ResponseCodeEnum? _code;
  AttendanceEventsSync422ResponseCodeEnum? get code => _$this._code;
  set code(AttendanceEventsSync422ResponseCodeEnum? code) =>
      _$this._code = code;

  AttendanceEventsSync422ResponseMessageEnum? _message;
  AttendanceEventsSync422ResponseMessageEnum? get message => _$this._message;
  set message(AttendanceEventsSync422ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceEventsSync422ResponseBuilder() {
    AttendanceEventsSync422Response._defaults(this);
  }

  AttendanceEventsSync422ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventsSync422Response other) {
    _$v = other as _$AttendanceEventsSync422Response;
  }

  @override
  void update(void Function(AttendanceEventsSync422ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventsSync422Response build() => _build();

  _$AttendanceEventsSync422Response _build() {
    final _$result = _$v ??
        _$AttendanceEventsSync422Response._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceEventsSync422Response', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceEventsSync422Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

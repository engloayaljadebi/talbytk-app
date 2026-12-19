// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_restore422_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceRestore422ResponseCodeEnum
    _$attendanceRestore422ResponseCodeEnum_invalidAttendanceRequest =
    const AttendanceRestore422ResponseCodeEnum._('invalidAttendanceRequest');

AttendanceRestore422ResponseCodeEnum
    _$attendanceRestore422ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'invalidAttendanceRequest':
      return _$attendanceRestore422ResponseCodeEnum_invalidAttendanceRequest;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore422ResponseCodeEnum>
    _$attendanceRestore422ResponseCodeEnumValues = BuiltSet<
        AttendanceRestore422ResponseCodeEnum>(const <AttendanceRestore422ResponseCodeEnum>[
  _$attendanceRestore422ResponseCodeEnum_invalidAttendanceRequest,
]);

const AttendanceRestore422ResponseMessageEnum
    _$attendanceRestore422ResponseMessageEnum_invalidAttendanceRestoreParametersPeriod =
    const AttendanceRestore422ResponseMessageEnum._(
        'invalidAttendanceRestoreParametersPeriod');

AttendanceRestore422ResponseMessageEnum
    _$attendanceRestore422ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'invalidAttendanceRestoreParametersPeriod':
      return _$attendanceRestore422ResponseMessageEnum_invalidAttendanceRestoreParametersPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore422ResponseMessageEnum>
    _$attendanceRestore422ResponseMessageEnumValues = BuiltSet<
        AttendanceRestore422ResponseMessageEnum>(const <AttendanceRestore422ResponseMessageEnum>[
  _$attendanceRestore422ResponseMessageEnum_invalidAttendanceRestoreParametersPeriod,
]);

Serializer<AttendanceRestore422ResponseCodeEnum>
    _$attendanceRestore422ResponseCodeEnumSerializer =
    _$AttendanceRestore422ResponseCodeEnumSerializer();
Serializer<AttendanceRestore422ResponseMessageEnum>
    _$attendanceRestore422ResponseMessageEnumSerializer =
    _$AttendanceRestore422ResponseMessageEnumSerializer();

class _$AttendanceRestore422ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceRestore422ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidAttendanceRequest': 'invalid_attendance_request',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'invalid_attendance_request': 'invalidAttendanceRequest',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore422ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceRestore422ResponseCodeEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceRestore422ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore422ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore422ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore422ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceRestore422ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidAttendanceRestoreParametersPeriod':
        'Invalid attendance restore parameters.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Invalid attendance restore parameters.':
        'invalidAttendanceRestoreParametersPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore422ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceRestore422ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceRestore422ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore422ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore422ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore422Response extends AttendanceRestore422Response {
  @override
  final AttendanceRestore422ResponseCodeEnum code;
  @override
  final AttendanceRestore422ResponseMessageEnum message;

  factory _$AttendanceRestore422Response(
          [void Function(AttendanceRestore422ResponseBuilder)? updates]) =>
      (AttendanceRestore422ResponseBuilder()..update(updates))._build();

  _$AttendanceRestore422Response._({required this.code, required this.message})
      : super._();
  @override
  AttendanceRestore422Response rebuild(
          void Function(AttendanceRestore422ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceRestore422ResponseBuilder toBuilder() =>
      AttendanceRestore422ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceRestore422Response &&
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
    return (newBuiltValueToStringHelper(r'AttendanceRestore422Response')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceRestore422ResponseBuilder
    implements
        Builder<AttendanceRestore422Response,
            AttendanceRestore422ResponseBuilder> {
  _$AttendanceRestore422Response? _$v;

  AttendanceRestore422ResponseCodeEnum? _code;
  AttendanceRestore422ResponseCodeEnum? get code => _$this._code;
  set code(AttendanceRestore422ResponseCodeEnum? code) => _$this._code = code;

  AttendanceRestore422ResponseMessageEnum? _message;
  AttendanceRestore422ResponseMessageEnum? get message => _$this._message;
  set message(AttendanceRestore422ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceRestore422ResponseBuilder() {
    AttendanceRestore422Response._defaults(this);
  }

  AttendanceRestore422ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceRestore422Response other) {
    _$v = other as _$AttendanceRestore422Response;
  }

  @override
  void update(void Function(AttendanceRestore422ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceRestore422Response build() => _build();

  _$AttendanceRestore422Response _build() {
    final _$result = _$v ??
        _$AttendanceRestore422Response._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceRestore422Response', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceRestore422Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

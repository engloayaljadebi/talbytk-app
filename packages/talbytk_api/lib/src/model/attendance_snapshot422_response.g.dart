// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot422_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshot422ResponseCodeEnum
    _$attendanceSnapshot422ResponseCodeEnum_invalidAttendanceRequest =
    const AttendanceSnapshot422ResponseCodeEnum._('invalidAttendanceRequest');

AttendanceSnapshot422ResponseCodeEnum
    _$attendanceSnapshot422ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'invalidAttendanceRequest':
      return _$attendanceSnapshot422ResponseCodeEnum_invalidAttendanceRequest;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot422ResponseCodeEnum>
    _$attendanceSnapshot422ResponseCodeEnumValues = BuiltSet<
        AttendanceSnapshot422ResponseCodeEnum>(const <AttendanceSnapshot422ResponseCodeEnum>[
  _$attendanceSnapshot422ResponseCodeEnum_invalidAttendanceRequest,
]);

const AttendanceSnapshot422ResponseMessageEnum
    _$attendanceSnapshot422ResponseMessageEnum_invalidAttendanceReadParametersPeriod =
    const AttendanceSnapshot422ResponseMessageEnum._(
        'invalidAttendanceReadParametersPeriod');

AttendanceSnapshot422ResponseMessageEnum
    _$attendanceSnapshot422ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'invalidAttendanceReadParametersPeriod':
      return _$attendanceSnapshot422ResponseMessageEnum_invalidAttendanceReadParametersPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot422ResponseMessageEnum>
    _$attendanceSnapshot422ResponseMessageEnumValues = BuiltSet<
        AttendanceSnapshot422ResponseMessageEnum>(const <AttendanceSnapshot422ResponseMessageEnum>[
  _$attendanceSnapshot422ResponseMessageEnum_invalidAttendanceReadParametersPeriod,
]);

Serializer<AttendanceSnapshot422ResponseCodeEnum>
    _$attendanceSnapshot422ResponseCodeEnumSerializer =
    _$AttendanceSnapshot422ResponseCodeEnumSerializer();
Serializer<AttendanceSnapshot422ResponseMessageEnum>
    _$attendanceSnapshot422ResponseMessageEnumSerializer =
    _$AttendanceSnapshot422ResponseMessageEnumSerializer();

class _$AttendanceSnapshot422ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshot422ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidAttendanceRequest': 'invalid_attendance_request',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'invalid_attendance_request': 'invalidAttendanceRequest',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot422ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot422ResponseCodeEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceSnapshot422ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot422ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot422ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot422ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshot422ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidAttendanceReadParametersPeriod':
        'Invalid attendance read parameters.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Invalid attendance read parameters.':
        'invalidAttendanceReadParametersPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot422ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot422ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshot422ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot422ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot422ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot422Response extends AttendanceSnapshot422Response {
  @override
  final AttendanceSnapshot422ResponseCodeEnum code;
  @override
  final AttendanceSnapshot422ResponseMessageEnum message;

  factory _$AttendanceSnapshot422Response(
          [void Function(AttendanceSnapshot422ResponseBuilder)? updates]) =>
      (AttendanceSnapshot422ResponseBuilder()..update(updates))._build();

  _$AttendanceSnapshot422Response._({required this.code, required this.message})
      : super._();
  @override
  AttendanceSnapshot422Response rebuild(
          void Function(AttendanceSnapshot422ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshot422ResponseBuilder toBuilder() =>
      AttendanceSnapshot422ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshot422Response &&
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
    return (newBuiltValueToStringHelper(r'AttendanceSnapshot422Response')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceSnapshot422ResponseBuilder
    implements
        Builder<AttendanceSnapshot422Response,
            AttendanceSnapshot422ResponseBuilder> {
  _$AttendanceSnapshot422Response? _$v;

  AttendanceSnapshot422ResponseCodeEnum? _code;
  AttendanceSnapshot422ResponseCodeEnum? get code => _$this._code;
  set code(AttendanceSnapshot422ResponseCodeEnum? code) => _$this._code = code;

  AttendanceSnapshot422ResponseMessageEnum? _message;
  AttendanceSnapshot422ResponseMessageEnum? get message => _$this._message;
  set message(AttendanceSnapshot422ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceSnapshot422ResponseBuilder() {
    AttendanceSnapshot422Response._defaults(this);
  }

  AttendanceSnapshot422ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshot422Response other) {
    _$v = other as _$AttendanceSnapshot422Response;
  }

  @override
  void update(void Function(AttendanceSnapshot422ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshot422Response build() => _build();

  _$AttendanceSnapshot422Response _build() {
    final _$result = _$v ??
        _$AttendanceSnapshot422Response._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceSnapshot422Response', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceSnapshot422Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot409_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshot409ResponseCodeEnum
    _$attendanceSnapshot409ResponseCodeEnum_attendanceReadConflict =
    const AttendanceSnapshot409ResponseCodeEnum._('attendanceReadConflict');

AttendanceSnapshot409ResponseCodeEnum
    _$attendanceSnapshot409ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceReadConflict':
      return _$attendanceSnapshot409ResponseCodeEnum_attendanceReadConflict;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot409ResponseCodeEnum>
    _$attendanceSnapshot409ResponseCodeEnumValues = BuiltSet<
        AttendanceSnapshot409ResponseCodeEnum>(const <AttendanceSnapshot409ResponseCodeEnum>[
  _$attendanceSnapshot409ResponseCodeEnum_attendanceReadConflict,
]);

const AttendanceSnapshot409ResponseMessageEnum
    _$attendanceSnapshot409ResponseMessageEnum_attendanceContextOrRangeUnavailablePeriod =
    const AttendanceSnapshot409ResponseMessageEnum._(
        'attendanceContextOrRangeUnavailablePeriod');

AttendanceSnapshot409ResponseMessageEnum
    _$attendanceSnapshot409ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceContextOrRangeUnavailablePeriod':
      return _$attendanceSnapshot409ResponseMessageEnum_attendanceContextOrRangeUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot409ResponseMessageEnum>
    _$attendanceSnapshot409ResponseMessageEnumValues = BuiltSet<
        AttendanceSnapshot409ResponseMessageEnum>(const <AttendanceSnapshot409ResponseMessageEnum>[
  _$attendanceSnapshot409ResponseMessageEnum_attendanceContextOrRangeUnavailablePeriod,
]);

Serializer<AttendanceSnapshot409ResponseCodeEnum>
    _$attendanceSnapshot409ResponseCodeEnumSerializer =
    _$AttendanceSnapshot409ResponseCodeEnumSerializer();
Serializer<AttendanceSnapshot409ResponseMessageEnum>
    _$attendanceSnapshot409ResponseMessageEnumSerializer =
    _$AttendanceSnapshot409ResponseMessageEnumSerializer();

class _$AttendanceSnapshot409ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshot409ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceReadConflict': 'attendance_read_conflict',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_read_conflict': 'attendanceReadConflict',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot409ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot409ResponseCodeEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceSnapshot409ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot409ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot409ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot409ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshot409ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceContextOrRangeUnavailablePeriod':
        'Attendance context or range unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance context or range unavailable.':
        'attendanceContextOrRangeUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot409ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot409ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshot409ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot409ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot409ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot409Response extends AttendanceSnapshot409Response {
  @override
  final AttendanceSnapshot409ResponseCodeEnum code;
  @override
  final AttendanceSnapshot409ResponseMessageEnum message;

  factory _$AttendanceSnapshot409Response(
          [void Function(AttendanceSnapshot409ResponseBuilder)? updates]) =>
      (AttendanceSnapshot409ResponseBuilder()..update(updates))._build();

  _$AttendanceSnapshot409Response._({required this.code, required this.message})
      : super._();
  @override
  AttendanceSnapshot409Response rebuild(
          void Function(AttendanceSnapshot409ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshot409ResponseBuilder toBuilder() =>
      AttendanceSnapshot409ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshot409Response &&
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
    return (newBuiltValueToStringHelper(r'AttendanceSnapshot409Response')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceSnapshot409ResponseBuilder
    implements
        Builder<AttendanceSnapshot409Response,
            AttendanceSnapshot409ResponseBuilder> {
  _$AttendanceSnapshot409Response? _$v;

  AttendanceSnapshot409ResponseCodeEnum? _code;
  AttendanceSnapshot409ResponseCodeEnum? get code => _$this._code;
  set code(AttendanceSnapshot409ResponseCodeEnum? code) => _$this._code = code;

  AttendanceSnapshot409ResponseMessageEnum? _message;
  AttendanceSnapshot409ResponseMessageEnum? get message => _$this._message;
  set message(AttendanceSnapshot409ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceSnapshot409ResponseBuilder() {
    AttendanceSnapshot409Response._defaults(this);
  }

  AttendanceSnapshot409ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshot409Response other) {
    _$v = other as _$AttendanceSnapshot409Response;
  }

  @override
  void update(void Function(AttendanceSnapshot409ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshot409Response build() => _build();

  _$AttendanceSnapshot409Response _build() {
    final _$result = _$v ??
        _$AttendanceSnapshot409Response._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceSnapshot409Response', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceSnapshot409Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

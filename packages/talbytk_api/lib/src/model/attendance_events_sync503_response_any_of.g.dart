// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_events_sync503_response_any_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventsSync503ResponseAnyOfCodeEnum
    _$attendanceEventsSync503ResponseAnyOfCodeEnum_attendanceUnavailable =
    const AttendanceEventsSync503ResponseAnyOfCodeEnum._(
        'attendanceUnavailable');

AttendanceEventsSync503ResponseAnyOfCodeEnum
    _$attendanceEventsSync503ResponseAnyOfCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceUnavailable':
      return _$attendanceEventsSync503ResponseAnyOfCodeEnum_attendanceUnavailable;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync503ResponseAnyOfCodeEnum>
    _$attendanceEventsSync503ResponseAnyOfCodeEnumValues = BuiltSet<
        AttendanceEventsSync503ResponseAnyOfCodeEnum>(const <AttendanceEventsSync503ResponseAnyOfCodeEnum>[
  _$attendanceEventsSync503ResponseAnyOfCodeEnum_attendanceUnavailable,
]);

const AttendanceEventsSync503ResponseAnyOfMessageEnum
    _$attendanceEventsSync503ResponseAnyOfMessageEnum_attendanceEventsUnavailablePeriod =
    const AttendanceEventsSync503ResponseAnyOfMessageEnum._(
        'attendanceEventsUnavailablePeriod');

AttendanceEventsSync503ResponseAnyOfMessageEnum
    _$attendanceEventsSync503ResponseAnyOfMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceEventsUnavailablePeriod':
      return _$attendanceEventsSync503ResponseAnyOfMessageEnum_attendanceEventsUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync503ResponseAnyOfMessageEnum>
    _$attendanceEventsSync503ResponseAnyOfMessageEnumValues = BuiltSet<
        AttendanceEventsSync503ResponseAnyOfMessageEnum>(const <AttendanceEventsSync503ResponseAnyOfMessageEnum>[
  _$attendanceEventsSync503ResponseAnyOfMessageEnum_attendanceEventsUnavailablePeriod,
]);

Serializer<AttendanceEventsSync503ResponseAnyOfCodeEnum>
    _$attendanceEventsSync503ResponseAnyOfCodeEnumSerializer =
    _$AttendanceEventsSync503ResponseAnyOfCodeEnumSerializer();
Serializer<AttendanceEventsSync503ResponseAnyOfMessageEnum>
    _$attendanceEventsSync503ResponseAnyOfMessageEnumSerializer =
    _$AttendanceEventsSync503ResponseAnyOfMessageEnumSerializer();

class _$AttendanceEventsSync503ResponseAnyOfCodeEnumSerializer
    implements
        PrimitiveSerializer<AttendanceEventsSync503ResponseAnyOfCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceUnavailable': 'attendance_unavailable',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_unavailable': 'attendanceUnavailable',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync503ResponseAnyOfCodeEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync503ResponseAnyOfCodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync503ResponseAnyOfCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync503ResponseAnyOfCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync503ResponseAnyOfCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync503ResponseAnyOfMessageEnumSerializer
    implements
        PrimitiveSerializer<AttendanceEventsSync503ResponseAnyOfMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceEventsUnavailablePeriod': 'Attendance events unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance events unavailable.': 'attendanceEventsUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync503ResponseAnyOfMessageEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync503ResponseAnyOfMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync503ResponseAnyOfMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync503ResponseAnyOfMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync503ResponseAnyOfMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync503ResponseAnyOf
    extends AttendanceEventsSync503ResponseAnyOf {
  @override
  final AttendanceEventsSync503ResponseAnyOfCodeEnum code;
  @override
  final AttendanceEventsSync503ResponseAnyOfMessageEnum message;

  factory _$AttendanceEventsSync503ResponseAnyOf(
          [void Function(AttendanceEventsSync503ResponseAnyOfBuilder)?
              updates]) =>
      (AttendanceEventsSync503ResponseAnyOfBuilder()..update(updates))._build();

  _$AttendanceEventsSync503ResponseAnyOf._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceEventsSync503ResponseAnyOf rebuild(
          void Function(AttendanceEventsSync503ResponseAnyOfBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventsSync503ResponseAnyOfBuilder toBuilder() =>
      AttendanceEventsSync503ResponseAnyOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventsSync503ResponseAnyOf &&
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
    return (newBuiltValueToStringHelper(r'AttendanceEventsSync503ResponseAnyOf')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceEventsSync503ResponseAnyOfBuilder
    implements
        Builder<AttendanceEventsSync503ResponseAnyOf,
            AttendanceEventsSync503ResponseAnyOfBuilder> {
  _$AttendanceEventsSync503ResponseAnyOf? _$v;

  AttendanceEventsSync503ResponseAnyOfCodeEnum? _code;
  AttendanceEventsSync503ResponseAnyOfCodeEnum? get code => _$this._code;
  set code(AttendanceEventsSync503ResponseAnyOfCodeEnum? code) =>
      _$this._code = code;

  AttendanceEventsSync503ResponseAnyOfMessageEnum? _message;
  AttendanceEventsSync503ResponseAnyOfMessageEnum? get message =>
      _$this._message;
  set message(AttendanceEventsSync503ResponseAnyOfMessageEnum? message) =>
      _$this._message = message;

  AttendanceEventsSync503ResponseAnyOfBuilder() {
    AttendanceEventsSync503ResponseAnyOf._defaults(this);
  }

  AttendanceEventsSync503ResponseAnyOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventsSync503ResponseAnyOf other) {
    _$v = other as _$AttendanceEventsSync503ResponseAnyOf;
  }

  @override
  void update(
      void Function(AttendanceEventsSync503ResponseAnyOfBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventsSync503ResponseAnyOf build() => _build();

  _$AttendanceEventsSync503ResponseAnyOf _build() {
    final _$result = _$v ??
        _$AttendanceEventsSync503ResponseAnyOf._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceEventsSync503ResponseAnyOf', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceEventsSync503ResponseAnyOf', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

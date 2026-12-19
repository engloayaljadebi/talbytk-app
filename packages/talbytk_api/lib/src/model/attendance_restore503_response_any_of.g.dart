// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_restore503_response_any_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceRestore503ResponseAnyOfCodeEnum
    _$attendanceRestore503ResponseAnyOfCodeEnum_attendanceUnavailable =
    const AttendanceRestore503ResponseAnyOfCodeEnum._('attendanceUnavailable');

AttendanceRestore503ResponseAnyOfCodeEnum
    _$attendanceRestore503ResponseAnyOfCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceUnavailable':
      return _$attendanceRestore503ResponseAnyOfCodeEnum_attendanceUnavailable;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore503ResponseAnyOfCodeEnum>
    _$attendanceRestore503ResponseAnyOfCodeEnumValues = BuiltSet<
        AttendanceRestore503ResponseAnyOfCodeEnum>(const <AttendanceRestore503ResponseAnyOfCodeEnum>[
  _$attendanceRestore503ResponseAnyOfCodeEnum_attendanceUnavailable,
]);

const AttendanceRestore503ResponseAnyOfMessageEnum
    _$attendanceRestore503ResponseAnyOfMessageEnum_attendanceRestoreUnavailablePeriod =
    const AttendanceRestore503ResponseAnyOfMessageEnum._(
        'attendanceRestoreUnavailablePeriod');

AttendanceRestore503ResponseAnyOfMessageEnum
    _$attendanceRestore503ResponseAnyOfMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceRestoreUnavailablePeriod':
      return _$attendanceRestore503ResponseAnyOfMessageEnum_attendanceRestoreUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore503ResponseAnyOfMessageEnum>
    _$attendanceRestore503ResponseAnyOfMessageEnumValues = BuiltSet<
        AttendanceRestore503ResponseAnyOfMessageEnum>(const <AttendanceRestore503ResponseAnyOfMessageEnum>[
  _$attendanceRestore503ResponseAnyOfMessageEnum_attendanceRestoreUnavailablePeriod,
]);

Serializer<AttendanceRestore503ResponseAnyOfCodeEnum>
    _$attendanceRestore503ResponseAnyOfCodeEnumSerializer =
    _$AttendanceRestore503ResponseAnyOfCodeEnumSerializer();
Serializer<AttendanceRestore503ResponseAnyOfMessageEnum>
    _$attendanceRestore503ResponseAnyOfMessageEnumSerializer =
    _$AttendanceRestore503ResponseAnyOfMessageEnumSerializer();

class _$AttendanceRestore503ResponseAnyOfCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceRestore503ResponseAnyOfCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceUnavailable': 'attendance_unavailable',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_unavailable': 'attendanceUnavailable',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore503ResponseAnyOfCodeEnum
  ];
  @override
  final String wireName = 'AttendanceRestore503ResponseAnyOfCodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceRestore503ResponseAnyOfCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore503ResponseAnyOfCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore503ResponseAnyOfCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore503ResponseAnyOfMessageEnumSerializer
    implements
        PrimitiveSerializer<AttendanceRestore503ResponseAnyOfMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceRestoreUnavailablePeriod': 'Attendance restore unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance restore unavailable.': 'attendanceRestoreUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore503ResponseAnyOfMessageEnum
  ];
  @override
  final String wireName = 'AttendanceRestore503ResponseAnyOfMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceRestore503ResponseAnyOfMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore503ResponseAnyOfMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore503ResponseAnyOfMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore503ResponseAnyOf
    extends AttendanceRestore503ResponseAnyOf {
  @override
  final AttendanceRestore503ResponseAnyOfCodeEnum code;
  @override
  final AttendanceRestore503ResponseAnyOfMessageEnum message;

  factory _$AttendanceRestore503ResponseAnyOf(
          [void Function(AttendanceRestore503ResponseAnyOfBuilder)? updates]) =>
      (AttendanceRestore503ResponseAnyOfBuilder()..update(updates))._build();

  _$AttendanceRestore503ResponseAnyOf._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceRestore503ResponseAnyOf rebuild(
          void Function(AttendanceRestore503ResponseAnyOfBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceRestore503ResponseAnyOfBuilder toBuilder() =>
      AttendanceRestore503ResponseAnyOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceRestore503ResponseAnyOf &&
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
    return (newBuiltValueToStringHelper(r'AttendanceRestore503ResponseAnyOf')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceRestore503ResponseAnyOfBuilder
    implements
        Builder<AttendanceRestore503ResponseAnyOf,
            AttendanceRestore503ResponseAnyOfBuilder> {
  _$AttendanceRestore503ResponseAnyOf? _$v;

  AttendanceRestore503ResponseAnyOfCodeEnum? _code;
  AttendanceRestore503ResponseAnyOfCodeEnum? get code => _$this._code;
  set code(AttendanceRestore503ResponseAnyOfCodeEnum? code) =>
      _$this._code = code;

  AttendanceRestore503ResponseAnyOfMessageEnum? _message;
  AttendanceRestore503ResponseAnyOfMessageEnum? get message => _$this._message;
  set message(AttendanceRestore503ResponseAnyOfMessageEnum? message) =>
      _$this._message = message;

  AttendanceRestore503ResponseAnyOfBuilder() {
    AttendanceRestore503ResponseAnyOf._defaults(this);
  }

  AttendanceRestore503ResponseAnyOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceRestore503ResponseAnyOf other) {
    _$v = other as _$AttendanceRestore503ResponseAnyOf;
  }

  @override
  void update(
      void Function(AttendanceRestore503ResponseAnyOfBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceRestore503ResponseAnyOf build() => _build();

  _$AttendanceRestore503ResponseAnyOf _build() {
    final _$result = _$v ??
        _$AttendanceRestore503ResponseAnyOf._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceRestore503ResponseAnyOf', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceRestore503ResponseAnyOf', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

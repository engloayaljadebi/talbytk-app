// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot503_response_any_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshot503ResponseAnyOfCodeEnum
    _$attendanceSnapshot503ResponseAnyOfCodeEnum_attendanceUnavailable =
    const AttendanceSnapshot503ResponseAnyOfCodeEnum._('attendanceUnavailable');

AttendanceSnapshot503ResponseAnyOfCodeEnum
    _$attendanceSnapshot503ResponseAnyOfCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceUnavailable':
      return _$attendanceSnapshot503ResponseAnyOfCodeEnum_attendanceUnavailable;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot503ResponseAnyOfCodeEnum>
    _$attendanceSnapshot503ResponseAnyOfCodeEnumValues = BuiltSet<
        AttendanceSnapshot503ResponseAnyOfCodeEnum>(const <AttendanceSnapshot503ResponseAnyOfCodeEnum>[
  _$attendanceSnapshot503ResponseAnyOfCodeEnum_attendanceUnavailable,
]);

const AttendanceSnapshot503ResponseAnyOfMessageEnum
    _$attendanceSnapshot503ResponseAnyOfMessageEnum_attendanceReadsUnavailablePeriod =
    const AttendanceSnapshot503ResponseAnyOfMessageEnum._(
        'attendanceReadsUnavailablePeriod');

AttendanceSnapshot503ResponseAnyOfMessageEnum
    _$attendanceSnapshot503ResponseAnyOfMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceReadsUnavailablePeriod':
      return _$attendanceSnapshot503ResponseAnyOfMessageEnum_attendanceReadsUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot503ResponseAnyOfMessageEnum>
    _$attendanceSnapshot503ResponseAnyOfMessageEnumValues = BuiltSet<
        AttendanceSnapshot503ResponseAnyOfMessageEnum>(const <AttendanceSnapshot503ResponseAnyOfMessageEnum>[
  _$attendanceSnapshot503ResponseAnyOfMessageEnum_attendanceReadsUnavailablePeriod,
]);

Serializer<AttendanceSnapshot503ResponseAnyOfCodeEnum>
    _$attendanceSnapshot503ResponseAnyOfCodeEnumSerializer =
    _$AttendanceSnapshot503ResponseAnyOfCodeEnumSerializer();
Serializer<AttendanceSnapshot503ResponseAnyOfMessageEnum>
    _$attendanceSnapshot503ResponseAnyOfMessageEnumSerializer =
    _$AttendanceSnapshot503ResponseAnyOfMessageEnumSerializer();

class _$AttendanceSnapshot503ResponseAnyOfCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshot503ResponseAnyOfCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceUnavailable': 'attendance_unavailable',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_unavailable': 'attendanceUnavailable',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot503ResponseAnyOfCodeEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot503ResponseAnyOfCodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshot503ResponseAnyOfCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot503ResponseAnyOfCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot503ResponseAnyOfCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot503ResponseAnyOfMessageEnumSerializer
    implements
        PrimitiveSerializer<AttendanceSnapshot503ResponseAnyOfMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceReadsUnavailablePeriod': 'Attendance reads unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance reads unavailable.': 'attendanceReadsUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot503ResponseAnyOfMessageEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot503ResponseAnyOfMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshot503ResponseAnyOfMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot503ResponseAnyOfMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot503ResponseAnyOfMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot503ResponseAnyOf
    extends AttendanceSnapshot503ResponseAnyOf {
  @override
  final AttendanceSnapshot503ResponseAnyOfCodeEnum code;
  @override
  final AttendanceSnapshot503ResponseAnyOfMessageEnum message;

  factory _$AttendanceSnapshot503ResponseAnyOf(
          [void Function(AttendanceSnapshot503ResponseAnyOfBuilder)?
              updates]) =>
      (AttendanceSnapshot503ResponseAnyOfBuilder()..update(updates))._build();

  _$AttendanceSnapshot503ResponseAnyOf._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceSnapshot503ResponseAnyOf rebuild(
          void Function(AttendanceSnapshot503ResponseAnyOfBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshot503ResponseAnyOfBuilder toBuilder() =>
      AttendanceSnapshot503ResponseAnyOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshot503ResponseAnyOf &&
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
    return (newBuiltValueToStringHelper(r'AttendanceSnapshot503ResponseAnyOf')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceSnapshot503ResponseAnyOfBuilder
    implements
        Builder<AttendanceSnapshot503ResponseAnyOf,
            AttendanceSnapshot503ResponseAnyOfBuilder> {
  _$AttendanceSnapshot503ResponseAnyOf? _$v;

  AttendanceSnapshot503ResponseAnyOfCodeEnum? _code;
  AttendanceSnapshot503ResponseAnyOfCodeEnum? get code => _$this._code;
  set code(AttendanceSnapshot503ResponseAnyOfCodeEnum? code) =>
      _$this._code = code;

  AttendanceSnapshot503ResponseAnyOfMessageEnum? _message;
  AttendanceSnapshot503ResponseAnyOfMessageEnum? get message => _$this._message;
  set message(AttendanceSnapshot503ResponseAnyOfMessageEnum? message) =>
      _$this._message = message;

  AttendanceSnapshot503ResponseAnyOfBuilder() {
    AttendanceSnapshot503ResponseAnyOf._defaults(this);
  }

  AttendanceSnapshot503ResponseAnyOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshot503ResponseAnyOf other) {
    _$v = other as _$AttendanceSnapshot503ResponseAnyOf;
  }

  @override
  void update(
      void Function(AttendanceSnapshot503ResponseAnyOfBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshot503ResponseAnyOf build() => _build();

  _$AttendanceSnapshot503ResponseAnyOf _build() {
    final _$result = _$v ??
        _$AttendanceSnapshot503ResponseAnyOf._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceSnapshot503ResponseAnyOf', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceSnapshot503ResponseAnyOf', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

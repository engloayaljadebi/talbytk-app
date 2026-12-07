// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot503_response_any_of1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshot503ResponseAnyOf1CodeEnum
    _$attendanceSnapshot503ResponseAnyOf1CodeEnum_attendanceDisabled =
    const AttendanceSnapshot503ResponseAnyOf1CodeEnum._('attendanceDisabled');

AttendanceSnapshot503ResponseAnyOf1CodeEnum
    _$attendanceSnapshot503ResponseAnyOf1CodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceDisabled':
      return _$attendanceSnapshot503ResponseAnyOf1CodeEnum_attendanceDisabled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot503ResponseAnyOf1CodeEnum>
    _$attendanceSnapshot503ResponseAnyOf1CodeEnumValues = BuiltSet<
        AttendanceSnapshot503ResponseAnyOf1CodeEnum>(const <AttendanceSnapshot503ResponseAnyOf1CodeEnum>[
  _$attendanceSnapshot503ResponseAnyOf1CodeEnum_attendanceDisabled,
]);

const AttendanceSnapshot503ResponseAnyOf1MessageEnum
    _$attendanceSnapshot503ResponseAnyOf1MessageEnum_attendanceReadsUnavailablePeriod =
    const AttendanceSnapshot503ResponseAnyOf1MessageEnum._(
        'attendanceReadsUnavailablePeriod');

AttendanceSnapshot503ResponseAnyOf1MessageEnum
    _$attendanceSnapshot503ResponseAnyOf1MessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceReadsUnavailablePeriod':
      return _$attendanceSnapshot503ResponseAnyOf1MessageEnum_attendanceReadsUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot503ResponseAnyOf1MessageEnum>
    _$attendanceSnapshot503ResponseAnyOf1MessageEnumValues = BuiltSet<
        AttendanceSnapshot503ResponseAnyOf1MessageEnum>(const <AttendanceSnapshot503ResponseAnyOf1MessageEnum>[
  _$attendanceSnapshot503ResponseAnyOf1MessageEnum_attendanceReadsUnavailablePeriod,
]);

Serializer<AttendanceSnapshot503ResponseAnyOf1CodeEnum>
    _$attendanceSnapshot503ResponseAnyOf1CodeEnumSerializer =
    _$AttendanceSnapshot503ResponseAnyOf1CodeEnumSerializer();
Serializer<AttendanceSnapshot503ResponseAnyOf1MessageEnum>
    _$attendanceSnapshot503ResponseAnyOf1MessageEnumSerializer =
    _$AttendanceSnapshot503ResponseAnyOf1MessageEnumSerializer();

class _$AttendanceSnapshot503ResponseAnyOf1CodeEnumSerializer
    implements
        PrimitiveSerializer<AttendanceSnapshot503ResponseAnyOf1CodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceDisabled': 'attendance_disabled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_disabled': 'attendanceDisabled',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot503ResponseAnyOf1CodeEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot503ResponseAnyOf1CodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshot503ResponseAnyOf1CodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot503ResponseAnyOf1CodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot503ResponseAnyOf1CodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot503ResponseAnyOf1MessageEnumSerializer
    implements
        PrimitiveSerializer<AttendanceSnapshot503ResponseAnyOf1MessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceReadsUnavailablePeriod': 'Attendance reads unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance reads unavailable.': 'attendanceReadsUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot503ResponseAnyOf1MessageEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot503ResponseAnyOf1MessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshot503ResponseAnyOf1MessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot503ResponseAnyOf1MessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot503ResponseAnyOf1MessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot503ResponseAnyOf1
    extends AttendanceSnapshot503ResponseAnyOf1 {
  @override
  final AttendanceSnapshot503ResponseAnyOf1CodeEnum code;
  @override
  final AttendanceSnapshot503ResponseAnyOf1MessageEnum message;

  factory _$AttendanceSnapshot503ResponseAnyOf1(
          [void Function(AttendanceSnapshot503ResponseAnyOf1Builder)?
              updates]) =>
      (AttendanceSnapshot503ResponseAnyOf1Builder()..update(updates))._build();

  _$AttendanceSnapshot503ResponseAnyOf1._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceSnapshot503ResponseAnyOf1 rebuild(
          void Function(AttendanceSnapshot503ResponseAnyOf1Builder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshot503ResponseAnyOf1Builder toBuilder() =>
      AttendanceSnapshot503ResponseAnyOf1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshot503ResponseAnyOf1 &&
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
    return (newBuiltValueToStringHelper(r'AttendanceSnapshot503ResponseAnyOf1')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceSnapshot503ResponseAnyOf1Builder
    implements
        Builder<AttendanceSnapshot503ResponseAnyOf1,
            AttendanceSnapshot503ResponseAnyOf1Builder> {
  _$AttendanceSnapshot503ResponseAnyOf1? _$v;

  AttendanceSnapshot503ResponseAnyOf1CodeEnum? _code;
  AttendanceSnapshot503ResponseAnyOf1CodeEnum? get code => _$this._code;
  set code(AttendanceSnapshot503ResponseAnyOf1CodeEnum? code) =>
      _$this._code = code;

  AttendanceSnapshot503ResponseAnyOf1MessageEnum? _message;
  AttendanceSnapshot503ResponseAnyOf1MessageEnum? get message =>
      _$this._message;
  set message(AttendanceSnapshot503ResponseAnyOf1MessageEnum? message) =>
      _$this._message = message;

  AttendanceSnapshot503ResponseAnyOf1Builder() {
    AttendanceSnapshot503ResponseAnyOf1._defaults(this);
  }

  AttendanceSnapshot503ResponseAnyOf1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshot503ResponseAnyOf1 other) {
    _$v = other as _$AttendanceSnapshot503ResponseAnyOf1;
  }

  @override
  void update(
      void Function(AttendanceSnapshot503ResponseAnyOf1Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshot503ResponseAnyOf1 build() => _build();

  _$AttendanceSnapshot503ResponseAnyOf1 _build() {
    final _$result = _$v ??
        _$AttendanceSnapshot503ResponseAnyOf1._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceSnapshot503ResponseAnyOf1', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceSnapshot503ResponseAnyOf1', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

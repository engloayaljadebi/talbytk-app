// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_restore503_response_any_of1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceRestore503ResponseAnyOf1CodeEnum
    _$attendanceRestore503ResponseAnyOf1CodeEnum_attendanceDisabled =
    const AttendanceRestore503ResponseAnyOf1CodeEnum._('attendanceDisabled');

AttendanceRestore503ResponseAnyOf1CodeEnum
    _$attendanceRestore503ResponseAnyOf1CodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceDisabled':
      return _$attendanceRestore503ResponseAnyOf1CodeEnum_attendanceDisabled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore503ResponseAnyOf1CodeEnum>
    _$attendanceRestore503ResponseAnyOf1CodeEnumValues = BuiltSet<
        AttendanceRestore503ResponseAnyOf1CodeEnum>(const <AttendanceRestore503ResponseAnyOf1CodeEnum>[
  _$attendanceRestore503ResponseAnyOf1CodeEnum_attendanceDisabled,
]);

const AttendanceRestore503ResponseAnyOf1MessageEnum
    _$attendanceRestore503ResponseAnyOf1MessageEnum_attendanceRestoreUnavailablePeriod =
    const AttendanceRestore503ResponseAnyOf1MessageEnum._(
        'attendanceRestoreUnavailablePeriod');

AttendanceRestore503ResponseAnyOf1MessageEnum
    _$attendanceRestore503ResponseAnyOf1MessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceRestoreUnavailablePeriod':
      return _$attendanceRestore503ResponseAnyOf1MessageEnum_attendanceRestoreUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore503ResponseAnyOf1MessageEnum>
    _$attendanceRestore503ResponseAnyOf1MessageEnumValues = BuiltSet<
        AttendanceRestore503ResponseAnyOf1MessageEnum>(const <AttendanceRestore503ResponseAnyOf1MessageEnum>[
  _$attendanceRestore503ResponseAnyOf1MessageEnum_attendanceRestoreUnavailablePeriod,
]);

Serializer<AttendanceRestore503ResponseAnyOf1CodeEnum>
    _$attendanceRestore503ResponseAnyOf1CodeEnumSerializer =
    _$AttendanceRestore503ResponseAnyOf1CodeEnumSerializer();
Serializer<AttendanceRestore503ResponseAnyOf1MessageEnum>
    _$attendanceRestore503ResponseAnyOf1MessageEnumSerializer =
    _$AttendanceRestore503ResponseAnyOf1MessageEnumSerializer();

class _$AttendanceRestore503ResponseAnyOf1CodeEnumSerializer
    implements PrimitiveSerializer<AttendanceRestore503ResponseAnyOf1CodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceDisabled': 'attendance_disabled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_disabled': 'attendanceDisabled',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore503ResponseAnyOf1CodeEnum
  ];
  @override
  final String wireName = 'AttendanceRestore503ResponseAnyOf1CodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceRestore503ResponseAnyOf1CodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore503ResponseAnyOf1CodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore503ResponseAnyOf1CodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore503ResponseAnyOf1MessageEnumSerializer
    implements
        PrimitiveSerializer<AttendanceRestore503ResponseAnyOf1MessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceRestoreUnavailablePeriod': 'Attendance restore unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance restore unavailable.': 'attendanceRestoreUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore503ResponseAnyOf1MessageEnum
  ];
  @override
  final String wireName = 'AttendanceRestore503ResponseAnyOf1MessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceRestore503ResponseAnyOf1MessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore503ResponseAnyOf1MessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore503ResponseAnyOf1MessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore503ResponseAnyOf1
    extends AttendanceRestore503ResponseAnyOf1 {
  @override
  final AttendanceRestore503ResponseAnyOf1CodeEnum code;
  @override
  final AttendanceRestore503ResponseAnyOf1MessageEnum message;

  factory _$AttendanceRestore503ResponseAnyOf1(
          [void Function(AttendanceRestore503ResponseAnyOf1Builder)?
              updates]) =>
      (AttendanceRestore503ResponseAnyOf1Builder()..update(updates))._build();

  _$AttendanceRestore503ResponseAnyOf1._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceRestore503ResponseAnyOf1 rebuild(
          void Function(AttendanceRestore503ResponseAnyOf1Builder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceRestore503ResponseAnyOf1Builder toBuilder() =>
      AttendanceRestore503ResponseAnyOf1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceRestore503ResponseAnyOf1 &&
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
    return (newBuiltValueToStringHelper(r'AttendanceRestore503ResponseAnyOf1')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceRestore503ResponseAnyOf1Builder
    implements
        Builder<AttendanceRestore503ResponseAnyOf1,
            AttendanceRestore503ResponseAnyOf1Builder> {
  _$AttendanceRestore503ResponseAnyOf1? _$v;

  AttendanceRestore503ResponseAnyOf1CodeEnum? _code;
  AttendanceRestore503ResponseAnyOf1CodeEnum? get code => _$this._code;
  set code(AttendanceRestore503ResponseAnyOf1CodeEnum? code) =>
      _$this._code = code;

  AttendanceRestore503ResponseAnyOf1MessageEnum? _message;
  AttendanceRestore503ResponseAnyOf1MessageEnum? get message => _$this._message;
  set message(AttendanceRestore503ResponseAnyOf1MessageEnum? message) =>
      _$this._message = message;

  AttendanceRestore503ResponseAnyOf1Builder() {
    AttendanceRestore503ResponseAnyOf1._defaults(this);
  }

  AttendanceRestore503ResponseAnyOf1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceRestore503ResponseAnyOf1 other) {
    _$v = other as _$AttendanceRestore503ResponseAnyOf1;
  }

  @override
  void update(
      void Function(AttendanceRestore503ResponseAnyOf1Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceRestore503ResponseAnyOf1 build() => _build();

  _$AttendanceRestore503ResponseAnyOf1 _build() {
    final _$result = _$v ??
        _$AttendanceRestore503ResponseAnyOf1._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceRestore503ResponseAnyOf1', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceRestore503ResponseAnyOf1', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

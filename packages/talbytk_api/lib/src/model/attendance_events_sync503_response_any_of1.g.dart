// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_events_sync503_response_any_of1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventsSync503ResponseAnyOf1CodeEnum
    _$attendanceEventsSync503ResponseAnyOf1CodeEnum_attendanceDisabled =
    const AttendanceEventsSync503ResponseAnyOf1CodeEnum._('attendanceDisabled');

AttendanceEventsSync503ResponseAnyOf1CodeEnum
    _$attendanceEventsSync503ResponseAnyOf1CodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceDisabled':
      return _$attendanceEventsSync503ResponseAnyOf1CodeEnum_attendanceDisabled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync503ResponseAnyOf1CodeEnum>
    _$attendanceEventsSync503ResponseAnyOf1CodeEnumValues = BuiltSet<
        AttendanceEventsSync503ResponseAnyOf1CodeEnum>(const <AttendanceEventsSync503ResponseAnyOf1CodeEnum>[
  _$attendanceEventsSync503ResponseAnyOf1CodeEnum_attendanceDisabled,
]);

const AttendanceEventsSync503ResponseAnyOf1MessageEnum
    _$attendanceEventsSync503ResponseAnyOf1MessageEnum_attendanceEventsUnavailablePeriod =
    const AttendanceEventsSync503ResponseAnyOf1MessageEnum._(
        'attendanceEventsUnavailablePeriod');

AttendanceEventsSync503ResponseAnyOf1MessageEnum
    _$attendanceEventsSync503ResponseAnyOf1MessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceEventsUnavailablePeriod':
      return _$attendanceEventsSync503ResponseAnyOf1MessageEnum_attendanceEventsUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync503ResponseAnyOf1MessageEnum>
    _$attendanceEventsSync503ResponseAnyOf1MessageEnumValues = BuiltSet<
        AttendanceEventsSync503ResponseAnyOf1MessageEnum>(const <AttendanceEventsSync503ResponseAnyOf1MessageEnum>[
  _$attendanceEventsSync503ResponseAnyOf1MessageEnum_attendanceEventsUnavailablePeriod,
]);

Serializer<AttendanceEventsSync503ResponseAnyOf1CodeEnum>
    _$attendanceEventsSync503ResponseAnyOf1CodeEnumSerializer =
    _$AttendanceEventsSync503ResponseAnyOf1CodeEnumSerializer();
Serializer<AttendanceEventsSync503ResponseAnyOf1MessageEnum>
    _$attendanceEventsSync503ResponseAnyOf1MessageEnumSerializer =
    _$AttendanceEventsSync503ResponseAnyOf1MessageEnumSerializer();

class _$AttendanceEventsSync503ResponseAnyOf1CodeEnumSerializer
    implements
        PrimitiveSerializer<AttendanceEventsSync503ResponseAnyOf1CodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceDisabled': 'attendance_disabled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_disabled': 'attendanceDisabled',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync503ResponseAnyOf1CodeEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync503ResponseAnyOf1CodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync503ResponseAnyOf1CodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync503ResponseAnyOf1CodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync503ResponseAnyOf1CodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync503ResponseAnyOf1MessageEnumSerializer
    implements
        PrimitiveSerializer<AttendanceEventsSync503ResponseAnyOf1MessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceEventsUnavailablePeriod': 'Attendance events unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance events unavailable.': 'attendanceEventsUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync503ResponseAnyOf1MessageEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync503ResponseAnyOf1MessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync503ResponseAnyOf1MessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync503ResponseAnyOf1MessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync503ResponseAnyOf1MessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync503ResponseAnyOf1
    extends AttendanceEventsSync503ResponseAnyOf1 {
  @override
  final AttendanceEventsSync503ResponseAnyOf1CodeEnum code;
  @override
  final AttendanceEventsSync503ResponseAnyOf1MessageEnum message;

  factory _$AttendanceEventsSync503ResponseAnyOf1(
          [void Function(AttendanceEventsSync503ResponseAnyOf1Builder)?
              updates]) =>
      (AttendanceEventsSync503ResponseAnyOf1Builder()..update(updates))
          ._build();

  _$AttendanceEventsSync503ResponseAnyOf1._(
      {required this.code, required this.message})
      : super._();
  @override
  AttendanceEventsSync503ResponseAnyOf1 rebuild(
          void Function(AttendanceEventsSync503ResponseAnyOf1Builder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventsSync503ResponseAnyOf1Builder toBuilder() =>
      AttendanceEventsSync503ResponseAnyOf1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventsSync503ResponseAnyOf1 &&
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
    return (newBuiltValueToStringHelper(
            r'AttendanceEventsSync503ResponseAnyOf1')
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class AttendanceEventsSync503ResponseAnyOf1Builder
    implements
        Builder<AttendanceEventsSync503ResponseAnyOf1,
            AttendanceEventsSync503ResponseAnyOf1Builder> {
  _$AttendanceEventsSync503ResponseAnyOf1? _$v;

  AttendanceEventsSync503ResponseAnyOf1CodeEnum? _code;
  AttendanceEventsSync503ResponseAnyOf1CodeEnum? get code => _$this._code;
  set code(AttendanceEventsSync503ResponseAnyOf1CodeEnum? code) =>
      _$this._code = code;

  AttendanceEventsSync503ResponseAnyOf1MessageEnum? _message;
  AttendanceEventsSync503ResponseAnyOf1MessageEnum? get message =>
      _$this._message;
  set message(AttendanceEventsSync503ResponseAnyOf1MessageEnum? message) =>
      _$this._message = message;

  AttendanceEventsSync503ResponseAnyOf1Builder() {
    AttendanceEventsSync503ResponseAnyOf1._defaults(this);
  }

  AttendanceEventsSync503ResponseAnyOf1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventsSync503ResponseAnyOf1 other) {
    _$v = other as _$AttendanceEventsSync503ResponseAnyOf1;
  }

  @override
  void update(
      void Function(AttendanceEventsSync503ResponseAnyOf1Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventsSync503ResponseAnyOf1 build() => _build();

  _$AttendanceEventsSync503ResponseAnyOf1 _build() {
    final _$result = _$v ??
        _$AttendanceEventsSync503ResponseAnyOf1._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AttendanceEventsSync503ResponseAnyOf1', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendanceEventsSync503ResponseAnyOf1', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

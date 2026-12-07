// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_set422_response_any_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendancePinSet422ResponseAnyOfMessageEnum
    _$attendancePinSet422ResponseAnyOfMessageEnum_attendancePINVerificationDeniedPeriod =
    const AttendancePinSet422ResponseAnyOfMessageEnum._(
        'attendancePINVerificationDeniedPeriod');

AttendancePinSet422ResponseAnyOfMessageEnum
    _$attendancePinSet422ResponseAnyOfMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendancePINVerificationDeniedPeriod':
      return _$attendancePinSet422ResponseAnyOfMessageEnum_attendancePINVerificationDeniedPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendancePinSet422ResponseAnyOfMessageEnum>
    _$attendancePinSet422ResponseAnyOfMessageEnumValues = BuiltSet<
        AttendancePinSet422ResponseAnyOfMessageEnum>(const <AttendancePinSet422ResponseAnyOfMessageEnum>[
  _$attendancePinSet422ResponseAnyOfMessageEnum_attendancePINVerificationDeniedPeriod,
]);

Serializer<AttendancePinSet422ResponseAnyOfMessageEnum>
    _$attendancePinSet422ResponseAnyOfMessageEnumSerializer =
    _$AttendancePinSet422ResponseAnyOfMessageEnumSerializer();

class _$AttendancePinSet422ResponseAnyOfMessageEnumSerializer
    implements
        PrimitiveSerializer<AttendancePinSet422ResponseAnyOfMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendancePINVerificationDeniedPeriod':
        'Attendance PIN verification denied.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance PIN verification denied.':
        'attendancePINVerificationDeniedPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendancePinSet422ResponseAnyOfMessageEnum
  ];
  @override
  final String wireName = 'AttendancePinSet422ResponseAnyOfMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendancePinSet422ResponseAnyOfMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendancePinSet422ResponseAnyOfMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendancePinSet422ResponseAnyOfMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendancePinSet422ResponseAnyOf
    extends AttendancePinSet422ResponseAnyOf {
  @override
  final AttendancePinSet422ResponseAnyOfMessageEnum message;

  factory _$AttendancePinSet422ResponseAnyOf(
          [void Function(AttendancePinSet422ResponseAnyOfBuilder)? updates]) =>
      (AttendancePinSet422ResponseAnyOfBuilder()..update(updates))._build();

  _$AttendancePinSet422ResponseAnyOf._({required this.message}) : super._();
  @override
  AttendancePinSet422ResponseAnyOf rebuild(
          void Function(AttendancePinSet422ResponseAnyOfBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinSet422ResponseAnyOfBuilder toBuilder() =>
      AttendancePinSet422ResponseAnyOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinSet422ResponseAnyOf &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendancePinSet422ResponseAnyOf')
          ..add('message', message))
        .toString();
  }
}

class AttendancePinSet422ResponseAnyOfBuilder
    implements
        Builder<AttendancePinSet422ResponseAnyOf,
            AttendancePinSet422ResponseAnyOfBuilder> {
  _$AttendancePinSet422ResponseAnyOf? _$v;

  AttendancePinSet422ResponseAnyOfMessageEnum? _message;
  AttendancePinSet422ResponseAnyOfMessageEnum? get message => _$this._message;
  set message(AttendancePinSet422ResponseAnyOfMessageEnum? message) =>
      _$this._message = message;

  AttendancePinSet422ResponseAnyOfBuilder() {
    AttendancePinSet422ResponseAnyOf._defaults(this);
  }

  AttendancePinSet422ResponseAnyOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinSet422ResponseAnyOf other) {
    _$v = other as _$AttendancePinSet422ResponseAnyOf;
  }

  @override
  void update(void Function(AttendancePinSet422ResponseAnyOfBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinSet422ResponseAnyOf build() => _build();

  _$AttendancePinSet422ResponseAnyOf _build() {
    final _$result = _$v ??
        _$AttendancePinSet422ResponseAnyOf._(
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendancePinSet422ResponseAnyOf', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

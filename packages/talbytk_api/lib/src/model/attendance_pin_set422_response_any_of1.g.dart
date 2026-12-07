// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_set422_response_any_of1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendancePinSet422ResponseAnyOf1MessageEnum
    _$attendancePinSet422ResponseAnyOf1MessageEnum_pINMustBeAStringOf4To8ASCIIDigitsPeriod =
    const AttendancePinSet422ResponseAnyOf1MessageEnum._(
        'pINMustBeAStringOf4To8ASCIIDigitsPeriod');

AttendancePinSet422ResponseAnyOf1MessageEnum
    _$attendancePinSet422ResponseAnyOf1MessageEnumValueOf(String name) {
  switch (name) {
    case 'pINMustBeAStringOf4To8ASCIIDigitsPeriod':
      return _$attendancePinSet422ResponseAnyOf1MessageEnum_pINMustBeAStringOf4To8ASCIIDigitsPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendancePinSet422ResponseAnyOf1MessageEnum>
    _$attendancePinSet422ResponseAnyOf1MessageEnumValues = BuiltSet<
        AttendancePinSet422ResponseAnyOf1MessageEnum>(const <AttendancePinSet422ResponseAnyOf1MessageEnum>[
  _$attendancePinSet422ResponseAnyOf1MessageEnum_pINMustBeAStringOf4To8ASCIIDigitsPeriod,
]);

Serializer<AttendancePinSet422ResponseAnyOf1MessageEnum>
    _$attendancePinSet422ResponseAnyOf1MessageEnumSerializer =
    _$AttendancePinSet422ResponseAnyOf1MessageEnumSerializer();

class _$AttendancePinSet422ResponseAnyOf1MessageEnumSerializer
    implements
        PrimitiveSerializer<AttendancePinSet422ResponseAnyOf1MessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'pINMustBeAStringOf4To8ASCIIDigitsPeriod':
        'PIN must be a string of 4 to 8 ASCII digits.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PIN must be a string of 4 to 8 ASCII digits.':
        'pINMustBeAStringOf4To8ASCIIDigitsPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendancePinSet422ResponseAnyOf1MessageEnum
  ];
  @override
  final String wireName = 'AttendancePinSet422ResponseAnyOf1MessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendancePinSet422ResponseAnyOf1MessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendancePinSet422ResponseAnyOf1MessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendancePinSet422ResponseAnyOf1MessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendancePinSet422ResponseAnyOf1
    extends AttendancePinSet422ResponseAnyOf1 {
  @override
  final AttendancePinSet422ResponseAnyOf1MessageEnum message;

  factory _$AttendancePinSet422ResponseAnyOf1(
          [void Function(AttendancePinSet422ResponseAnyOf1Builder)? updates]) =>
      (AttendancePinSet422ResponseAnyOf1Builder()..update(updates))._build();

  _$AttendancePinSet422ResponseAnyOf1._({required this.message}) : super._();
  @override
  AttendancePinSet422ResponseAnyOf1 rebuild(
          void Function(AttendancePinSet422ResponseAnyOf1Builder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinSet422ResponseAnyOf1Builder toBuilder() =>
      AttendancePinSet422ResponseAnyOf1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinSet422ResponseAnyOf1 &&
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
    return (newBuiltValueToStringHelper(r'AttendancePinSet422ResponseAnyOf1')
          ..add('message', message))
        .toString();
  }
}

class AttendancePinSet422ResponseAnyOf1Builder
    implements
        Builder<AttendancePinSet422ResponseAnyOf1,
            AttendancePinSet422ResponseAnyOf1Builder> {
  _$AttendancePinSet422ResponseAnyOf1? _$v;

  AttendancePinSet422ResponseAnyOf1MessageEnum? _message;
  AttendancePinSet422ResponseAnyOf1MessageEnum? get message => _$this._message;
  set message(AttendancePinSet422ResponseAnyOf1MessageEnum? message) =>
      _$this._message = message;

  AttendancePinSet422ResponseAnyOf1Builder() {
    AttendancePinSet422ResponseAnyOf1._defaults(this);
  }

  AttendancePinSet422ResponseAnyOf1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinSet422ResponseAnyOf1 other) {
    _$v = other as _$AttendancePinSet422ResponseAnyOf1;
  }

  @override
  void update(
      void Function(AttendancePinSet422ResponseAnyOf1Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinSet422ResponseAnyOf1 build() => _build();

  _$AttendancePinSet422ResponseAnyOf1 _build() {
    final _$result = _$v ??
        _$AttendancePinSet422ResponseAnyOf1._(
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendancePinSet422ResponseAnyOf1', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

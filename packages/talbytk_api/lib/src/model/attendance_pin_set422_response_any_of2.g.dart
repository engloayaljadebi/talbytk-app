// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_set422_response_any_of2.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendancePinSet422ResponseAnyOf2MessageEnum
    _$attendancePinSet422ResponseAnyOf2MessageEnum_unexpectedRequestDataPeriod =
    const AttendancePinSet422ResponseAnyOf2MessageEnum._(
        'unexpectedRequestDataPeriod');

AttendancePinSet422ResponseAnyOf2MessageEnum
    _$attendancePinSet422ResponseAnyOf2MessageEnumValueOf(String name) {
  switch (name) {
    case 'unexpectedRequestDataPeriod':
      return _$attendancePinSet422ResponseAnyOf2MessageEnum_unexpectedRequestDataPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendancePinSet422ResponseAnyOf2MessageEnum>
    _$attendancePinSet422ResponseAnyOf2MessageEnumValues = BuiltSet<
        AttendancePinSet422ResponseAnyOf2MessageEnum>(const <AttendancePinSet422ResponseAnyOf2MessageEnum>[
  _$attendancePinSet422ResponseAnyOf2MessageEnum_unexpectedRequestDataPeriod,
]);

Serializer<AttendancePinSet422ResponseAnyOf2MessageEnum>
    _$attendancePinSet422ResponseAnyOf2MessageEnumSerializer =
    _$AttendancePinSet422ResponseAnyOf2MessageEnumSerializer();

class _$AttendancePinSet422ResponseAnyOf2MessageEnumSerializer
    implements
        PrimitiveSerializer<AttendancePinSet422ResponseAnyOf2MessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'unexpectedRequestDataPeriod': 'Unexpected request data.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Unexpected request data.': 'unexpectedRequestDataPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendancePinSet422ResponseAnyOf2MessageEnum
  ];
  @override
  final String wireName = 'AttendancePinSet422ResponseAnyOf2MessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendancePinSet422ResponseAnyOf2MessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendancePinSet422ResponseAnyOf2MessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendancePinSet422ResponseAnyOf2MessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendancePinSet422ResponseAnyOf2
    extends AttendancePinSet422ResponseAnyOf2 {
  @override
  final AttendancePinSet422ResponseAnyOf2MessageEnum message;

  factory _$AttendancePinSet422ResponseAnyOf2(
          [void Function(AttendancePinSet422ResponseAnyOf2Builder)? updates]) =>
      (AttendancePinSet422ResponseAnyOf2Builder()..update(updates))._build();

  _$AttendancePinSet422ResponseAnyOf2._({required this.message}) : super._();
  @override
  AttendancePinSet422ResponseAnyOf2 rebuild(
          void Function(AttendancePinSet422ResponseAnyOf2Builder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinSet422ResponseAnyOf2Builder toBuilder() =>
      AttendancePinSet422ResponseAnyOf2Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinSet422ResponseAnyOf2 &&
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
    return (newBuiltValueToStringHelper(r'AttendancePinSet422ResponseAnyOf2')
          ..add('message', message))
        .toString();
  }
}

class AttendancePinSet422ResponseAnyOf2Builder
    implements
        Builder<AttendancePinSet422ResponseAnyOf2,
            AttendancePinSet422ResponseAnyOf2Builder> {
  _$AttendancePinSet422ResponseAnyOf2? _$v;

  AttendancePinSet422ResponseAnyOf2MessageEnum? _message;
  AttendancePinSet422ResponseAnyOf2MessageEnum? get message => _$this._message;
  set message(AttendancePinSet422ResponseAnyOf2MessageEnum? message) =>
      _$this._message = message;

  AttendancePinSet422ResponseAnyOf2Builder() {
    AttendancePinSet422ResponseAnyOf2._defaults(this);
  }

  AttendancePinSet422ResponseAnyOf2Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinSet422ResponseAnyOf2 other) {
    _$v = other as _$AttendancePinSet422ResponseAnyOf2;
  }

  @override
  void update(
      void Function(AttendancePinSet422ResponseAnyOf2Builder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinSet422ResponseAnyOf2 build() => _build();

  _$AttendancePinSet422ResponseAnyOf2 _build() {
    final _$result = _$v ??
        _$AttendancePinSet422ResponseAnyOf2._(
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendancePinSet422ResponseAnyOf2', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

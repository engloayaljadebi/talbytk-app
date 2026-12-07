// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_set422_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendancePinSet422ResponseMessageEnum
    _$attendancePinSet422ResponseMessageEnum_unexpectedRequestDataPeriod =
    const AttendancePinSet422ResponseMessageEnum._(
        'unexpectedRequestDataPeriod');

AttendancePinSet422ResponseMessageEnum
    _$attendancePinSet422ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'unexpectedRequestDataPeriod':
      return _$attendancePinSet422ResponseMessageEnum_unexpectedRequestDataPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendancePinSet422ResponseMessageEnum>
    _$attendancePinSet422ResponseMessageEnumValues = BuiltSet<
        AttendancePinSet422ResponseMessageEnum>(const <AttendancePinSet422ResponseMessageEnum>[
  _$attendancePinSet422ResponseMessageEnum_unexpectedRequestDataPeriod,
]);

Serializer<AttendancePinSet422ResponseMessageEnum>
    _$attendancePinSet422ResponseMessageEnumSerializer =
    _$AttendancePinSet422ResponseMessageEnumSerializer();

class _$AttendancePinSet422ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendancePinSet422ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'unexpectedRequestDataPeriod': 'Unexpected request data.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Unexpected request data.': 'unexpectedRequestDataPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendancePinSet422ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendancePinSet422ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendancePinSet422ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendancePinSet422ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendancePinSet422ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendancePinSet422Response extends AttendancePinSet422Response {
  @override
  final AnyOf anyOf;

  factory _$AttendancePinSet422Response(
          [void Function(AttendancePinSet422ResponseBuilder)? updates]) =>
      (AttendancePinSet422ResponseBuilder()..update(updates))._build();

  _$AttendancePinSet422Response._({required this.anyOf}) : super._();
  @override
  AttendancePinSet422Response rebuild(
          void Function(AttendancePinSet422ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinSet422ResponseBuilder toBuilder() =>
      AttendancePinSet422ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinSet422Response && anyOf == other.anyOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, anyOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendancePinSet422Response')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class AttendancePinSet422ResponseBuilder
    implements
        Builder<AttendancePinSet422Response,
            AttendancePinSet422ResponseBuilder> {
  _$AttendancePinSet422Response? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  AttendancePinSet422ResponseBuilder() {
    AttendancePinSet422Response._defaults(this);
  }

  AttendancePinSet422ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinSet422Response other) {
    _$v = other as _$AttendancePinSet422Response;
  }

  @override
  void update(void Function(AttendancePinSet422ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinSet422Response build() => _build();

  _$AttendancePinSet422Response _build() {
    final _$result = _$v ??
        _$AttendancePinSet422Response._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'AttendancePinSet422Response', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

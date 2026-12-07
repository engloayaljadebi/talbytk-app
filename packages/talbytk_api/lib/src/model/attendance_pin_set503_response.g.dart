// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_set503_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendancePinSet503ResponseMessageEnum
    _$attendancePinSet503ResponseMessageEnum_attendancePINServiceUnavailablePeriod =
    const AttendancePinSet503ResponseMessageEnum._(
        'attendancePINServiceUnavailablePeriod');

AttendancePinSet503ResponseMessageEnum
    _$attendancePinSet503ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendancePINServiceUnavailablePeriod':
      return _$attendancePinSet503ResponseMessageEnum_attendancePINServiceUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendancePinSet503ResponseMessageEnum>
    _$attendancePinSet503ResponseMessageEnumValues = BuiltSet<
        AttendancePinSet503ResponseMessageEnum>(const <AttendancePinSet503ResponseMessageEnum>[
  _$attendancePinSet503ResponseMessageEnum_attendancePINServiceUnavailablePeriod,
]);

Serializer<AttendancePinSet503ResponseMessageEnum>
    _$attendancePinSet503ResponseMessageEnumSerializer =
    _$AttendancePinSet503ResponseMessageEnumSerializer();

class _$AttendancePinSet503ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendancePinSet503ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendancePINServiceUnavailablePeriod':
        'Attendance PIN service unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance PIN service unavailable.':
        'attendancePINServiceUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendancePinSet503ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendancePinSet503ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendancePinSet503ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendancePinSet503ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendancePinSet503ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendancePinSet503Response extends AttendancePinSet503Response {
  @override
  final AttendancePinSet503ResponseMessageEnum message;

  factory _$AttendancePinSet503Response(
          [void Function(AttendancePinSet503ResponseBuilder)? updates]) =>
      (AttendancePinSet503ResponseBuilder()..update(updates))._build();

  _$AttendancePinSet503Response._({required this.message}) : super._();
  @override
  AttendancePinSet503Response rebuild(
          void Function(AttendancePinSet503ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinSet503ResponseBuilder toBuilder() =>
      AttendancePinSet503ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinSet503Response && message == other.message;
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
    return (newBuiltValueToStringHelper(r'AttendancePinSet503Response')
          ..add('message', message))
        .toString();
  }
}

class AttendancePinSet503ResponseBuilder
    implements
        Builder<AttendancePinSet503Response,
            AttendancePinSet503ResponseBuilder> {
  _$AttendancePinSet503Response? _$v;

  AttendancePinSet503ResponseMessageEnum? _message;
  AttendancePinSet503ResponseMessageEnum? get message => _$this._message;
  set message(AttendancePinSet503ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendancePinSet503ResponseBuilder() {
    AttendancePinSet503Response._defaults(this);
  }

  AttendancePinSet503ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinSet503Response other) {
    _$v = other as _$AttendancePinSet503Response;
  }

  @override
  void update(void Function(AttendancePinSet503ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinSet503Response build() => _build();

  _$AttendancePinSet503Response _build() {
    final _$result = _$v ??
        _$AttendancePinSet503Response._(
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'AttendancePinSet503Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

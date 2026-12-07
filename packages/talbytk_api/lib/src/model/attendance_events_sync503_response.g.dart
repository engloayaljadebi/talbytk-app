// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_events_sync503_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceEventsSync503ResponseCodeEnum
    _$attendanceEventsSync503ResponseCodeEnum_attendanceDisabled =
    const AttendanceEventsSync503ResponseCodeEnum._('attendanceDisabled');

AttendanceEventsSync503ResponseCodeEnum
    _$attendanceEventsSync503ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceDisabled':
      return _$attendanceEventsSync503ResponseCodeEnum_attendanceDisabled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync503ResponseCodeEnum>
    _$attendanceEventsSync503ResponseCodeEnumValues = BuiltSet<
        AttendanceEventsSync503ResponseCodeEnum>(const <AttendanceEventsSync503ResponseCodeEnum>[
  _$attendanceEventsSync503ResponseCodeEnum_attendanceDisabled,
]);

const AttendanceEventsSync503ResponseMessageEnum
    _$attendanceEventsSync503ResponseMessageEnum_attendanceEventsUnavailablePeriod =
    const AttendanceEventsSync503ResponseMessageEnum._(
        'attendanceEventsUnavailablePeriod');

AttendanceEventsSync503ResponseMessageEnum
    _$attendanceEventsSync503ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceEventsUnavailablePeriod':
      return _$attendanceEventsSync503ResponseMessageEnum_attendanceEventsUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceEventsSync503ResponseMessageEnum>
    _$attendanceEventsSync503ResponseMessageEnumValues = BuiltSet<
        AttendanceEventsSync503ResponseMessageEnum>(const <AttendanceEventsSync503ResponseMessageEnum>[
  _$attendanceEventsSync503ResponseMessageEnum_attendanceEventsUnavailablePeriod,
]);

Serializer<AttendanceEventsSync503ResponseCodeEnum>
    _$attendanceEventsSync503ResponseCodeEnumSerializer =
    _$AttendanceEventsSync503ResponseCodeEnumSerializer();
Serializer<AttendanceEventsSync503ResponseMessageEnum>
    _$attendanceEventsSync503ResponseMessageEnumSerializer =
    _$AttendanceEventsSync503ResponseMessageEnumSerializer();

class _$AttendanceEventsSync503ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync503ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceDisabled': 'attendance_disabled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_disabled': 'attendanceDisabled',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync503ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync503ResponseCodeEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync503ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync503ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync503ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync503ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceEventsSync503ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceEventsUnavailablePeriod': 'Attendance events unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance events unavailable.': 'attendanceEventsUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceEventsSync503ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceEventsSync503ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceEventsSync503ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceEventsSync503ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceEventsSync503ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceEventsSync503Response
    extends AttendanceEventsSync503Response {
  @override
  final AnyOf anyOf;

  factory _$AttendanceEventsSync503Response(
          [void Function(AttendanceEventsSync503ResponseBuilder)? updates]) =>
      (AttendanceEventsSync503ResponseBuilder()..update(updates))._build();

  _$AttendanceEventsSync503Response._({required this.anyOf}) : super._();
  @override
  AttendanceEventsSync503Response rebuild(
          void Function(AttendanceEventsSync503ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceEventsSync503ResponseBuilder toBuilder() =>
      AttendanceEventsSync503ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceEventsSync503Response && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'AttendanceEventsSync503Response')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class AttendanceEventsSync503ResponseBuilder
    implements
        Builder<AttendanceEventsSync503Response,
            AttendanceEventsSync503ResponseBuilder> {
  _$AttendanceEventsSync503Response? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  AttendanceEventsSync503ResponseBuilder() {
    AttendanceEventsSync503Response._defaults(this);
  }

  AttendanceEventsSync503ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceEventsSync503Response other) {
    _$v = other as _$AttendanceEventsSync503Response;
  }

  @override
  void update(void Function(AttendanceEventsSync503ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceEventsSync503Response build() => _build();

  _$AttendanceEventsSync503Response _build() {
    final _$result = _$v ??
        _$AttendanceEventsSync503Response._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'AttendanceEventsSync503Response', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

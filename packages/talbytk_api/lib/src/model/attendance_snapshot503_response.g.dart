// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot503_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshot503ResponseCodeEnum
    _$attendanceSnapshot503ResponseCodeEnum_attendanceDisabled =
    const AttendanceSnapshot503ResponseCodeEnum._('attendanceDisabled');

AttendanceSnapshot503ResponseCodeEnum
    _$attendanceSnapshot503ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceDisabled':
      return _$attendanceSnapshot503ResponseCodeEnum_attendanceDisabled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot503ResponseCodeEnum>
    _$attendanceSnapshot503ResponseCodeEnumValues = BuiltSet<
        AttendanceSnapshot503ResponseCodeEnum>(const <AttendanceSnapshot503ResponseCodeEnum>[
  _$attendanceSnapshot503ResponseCodeEnum_attendanceDisabled,
]);

const AttendanceSnapshot503ResponseMessageEnum
    _$attendanceSnapshot503ResponseMessageEnum_attendanceReadsUnavailablePeriod =
    const AttendanceSnapshot503ResponseMessageEnum._(
        'attendanceReadsUnavailablePeriod');

AttendanceSnapshot503ResponseMessageEnum
    _$attendanceSnapshot503ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceReadsUnavailablePeriod':
      return _$attendanceSnapshot503ResponseMessageEnum_attendanceReadsUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshot503ResponseMessageEnum>
    _$attendanceSnapshot503ResponseMessageEnumValues = BuiltSet<
        AttendanceSnapshot503ResponseMessageEnum>(const <AttendanceSnapshot503ResponseMessageEnum>[
  _$attendanceSnapshot503ResponseMessageEnum_attendanceReadsUnavailablePeriod,
]);

Serializer<AttendanceSnapshot503ResponseCodeEnum>
    _$attendanceSnapshot503ResponseCodeEnumSerializer =
    _$AttendanceSnapshot503ResponseCodeEnumSerializer();
Serializer<AttendanceSnapshot503ResponseMessageEnum>
    _$attendanceSnapshot503ResponseMessageEnumSerializer =
    _$AttendanceSnapshot503ResponseMessageEnumSerializer();

class _$AttendanceSnapshot503ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshot503ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceDisabled': 'attendance_disabled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_disabled': 'attendanceDisabled',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot503ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot503ResponseCodeEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceSnapshot503ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot503ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot503ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot503ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshot503ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceReadsUnavailablePeriod': 'Attendance reads unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance reads unavailable.': 'attendanceReadsUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshot503ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshot503ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshot503ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshot503ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshot503ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot503Response extends AttendanceSnapshot503Response {
  @override
  final AnyOf anyOf;

  factory _$AttendanceSnapshot503Response(
          [void Function(AttendanceSnapshot503ResponseBuilder)? updates]) =>
      (AttendanceSnapshot503ResponseBuilder()..update(updates))._build();

  _$AttendanceSnapshot503Response._({required this.anyOf}) : super._();
  @override
  AttendanceSnapshot503Response rebuild(
          void Function(AttendanceSnapshot503ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshot503ResponseBuilder toBuilder() =>
      AttendanceSnapshot503ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshot503Response && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'AttendanceSnapshot503Response')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class AttendanceSnapshot503ResponseBuilder
    implements
        Builder<AttendanceSnapshot503Response,
            AttendanceSnapshot503ResponseBuilder> {
  _$AttendanceSnapshot503Response? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  AttendanceSnapshot503ResponseBuilder() {
    AttendanceSnapshot503Response._defaults(this);
  }

  AttendanceSnapshot503ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshot503Response other) {
    _$v = other as _$AttendanceSnapshot503Response;
  }

  @override
  void update(void Function(AttendanceSnapshot503ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshot503Response build() => _build();

  _$AttendanceSnapshot503Response _build() {
    final _$result = _$v ??
        _$AttendanceSnapshot503Response._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'AttendanceSnapshot503Response', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

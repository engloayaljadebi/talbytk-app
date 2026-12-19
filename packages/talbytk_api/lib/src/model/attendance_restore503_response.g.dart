// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_restore503_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceRestore503ResponseCodeEnum
    _$attendanceRestore503ResponseCodeEnum_attendanceDisabled =
    const AttendanceRestore503ResponseCodeEnum._('attendanceDisabled');

AttendanceRestore503ResponseCodeEnum
    _$attendanceRestore503ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'attendanceDisabled':
      return _$attendanceRestore503ResponseCodeEnum_attendanceDisabled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore503ResponseCodeEnum>
    _$attendanceRestore503ResponseCodeEnumValues = BuiltSet<
        AttendanceRestore503ResponseCodeEnum>(const <AttendanceRestore503ResponseCodeEnum>[
  _$attendanceRestore503ResponseCodeEnum_attendanceDisabled,
]);

const AttendanceRestore503ResponseMessageEnum
    _$attendanceRestore503ResponseMessageEnum_attendanceRestoreUnavailablePeriod =
    const AttendanceRestore503ResponseMessageEnum._(
        'attendanceRestoreUnavailablePeriod');

AttendanceRestore503ResponseMessageEnum
    _$attendanceRestore503ResponseMessageEnumValueOf(String name) {
  switch (name) {
    case 'attendanceRestoreUnavailablePeriod':
      return _$attendanceRestore503ResponseMessageEnum_attendanceRestoreUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceRestore503ResponseMessageEnum>
    _$attendanceRestore503ResponseMessageEnumValues = BuiltSet<
        AttendanceRestore503ResponseMessageEnum>(const <AttendanceRestore503ResponseMessageEnum>[
  _$attendanceRestore503ResponseMessageEnum_attendanceRestoreUnavailablePeriod,
]);

Serializer<AttendanceRestore503ResponseCodeEnum>
    _$attendanceRestore503ResponseCodeEnumSerializer =
    _$AttendanceRestore503ResponseCodeEnumSerializer();
Serializer<AttendanceRestore503ResponseMessageEnum>
    _$attendanceRestore503ResponseMessageEnumSerializer =
    _$AttendanceRestore503ResponseMessageEnumSerializer();

class _$AttendanceRestore503ResponseCodeEnumSerializer
    implements PrimitiveSerializer<AttendanceRestore503ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceDisabled': 'attendance_disabled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'attendance_disabled': 'attendanceDisabled',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore503ResponseCodeEnum
  ];
  @override
  final String wireName = 'AttendanceRestore503ResponseCodeEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceRestore503ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore503ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore503ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore503ResponseMessageEnumSerializer
    implements PrimitiveSerializer<AttendanceRestore503ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceRestoreUnavailablePeriod': 'Attendance restore unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance restore unavailable.': 'attendanceRestoreUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceRestore503ResponseMessageEnum
  ];
  @override
  final String wireName = 'AttendanceRestore503ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceRestore503ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceRestore503ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceRestore503ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceRestore503Response extends AttendanceRestore503Response {
  @override
  final AnyOf anyOf;

  factory _$AttendanceRestore503Response(
          [void Function(AttendanceRestore503ResponseBuilder)? updates]) =>
      (AttendanceRestore503ResponseBuilder()..update(updates))._build();

  _$AttendanceRestore503Response._({required this.anyOf}) : super._();
  @override
  AttendanceRestore503Response rebuild(
          void Function(AttendanceRestore503ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceRestore503ResponseBuilder toBuilder() =>
      AttendanceRestore503ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceRestore503Response && anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(r'AttendanceRestore503Response')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class AttendanceRestore503ResponseBuilder
    implements
        Builder<AttendanceRestore503Response,
            AttendanceRestore503ResponseBuilder> {
  _$AttendanceRestore503Response? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  AttendanceRestore503ResponseBuilder() {
    AttendanceRestore503Response._defaults(this);
  }

  AttendanceRestore503ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceRestore503Response other) {
    _$v = other as _$AttendanceRestore503Response;
  }

  @override
  void update(void Function(AttendanceRestore503ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceRestore503Response build() => _build();

  _$AttendanceRestore503Response _build() {
    final _$result = _$v ??
        _$AttendanceRestore503Response._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'AttendanceRestore503Response', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

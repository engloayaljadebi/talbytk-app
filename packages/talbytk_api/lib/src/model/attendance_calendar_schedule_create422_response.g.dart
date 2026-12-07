// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_calendar_schedule_create422_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceCalendarScheduleCreate422ResponseMessageEnum
    _$attendanceCalendarScheduleCreate422ResponseMessageEnum_invalidOperationPeriod =
    const AttendanceCalendarScheduleCreate422ResponseMessageEnum._(
        'invalidOperationPeriod');

AttendanceCalendarScheduleCreate422ResponseMessageEnum
    _$attendanceCalendarScheduleCreate422ResponseMessageEnumValueOf(
        String name) {
  switch (name) {
    case 'invalidOperationPeriod':
      return _$attendanceCalendarScheduleCreate422ResponseMessageEnum_invalidOperationPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceCalendarScheduleCreate422ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate422ResponseMessageEnumValues = BuiltSet<
        AttendanceCalendarScheduleCreate422ResponseMessageEnum>(const <AttendanceCalendarScheduleCreate422ResponseMessageEnum>[
  _$attendanceCalendarScheduleCreate422ResponseMessageEnum_invalidOperationPeriod,
]);

Serializer<AttendanceCalendarScheduleCreate422ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate422ResponseMessageEnumSerializer =
    _$AttendanceCalendarScheduleCreate422ResponseMessageEnumSerializer();

class _$AttendanceCalendarScheduleCreate422ResponseMessageEnumSerializer
    implements
        PrimitiveSerializer<
            AttendanceCalendarScheduleCreate422ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidOperationPeriod': 'Invalid operation.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Invalid operation.': 'invalidOperationPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceCalendarScheduleCreate422ResponseMessageEnum
  ];
  @override
  final String wireName =
      'AttendanceCalendarScheduleCreate422ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceCalendarScheduleCreate422ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceCalendarScheduleCreate422ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceCalendarScheduleCreate422ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceCalendarScheduleCreate422Response
    extends AttendanceCalendarScheduleCreate422Response {
  @override
  final AnyOf anyOf;

  factory _$AttendanceCalendarScheduleCreate422Response(
          [void Function(AttendanceCalendarScheduleCreate422ResponseBuilder)?
              updates]) =>
      (AttendanceCalendarScheduleCreate422ResponseBuilder()..update(updates))
          ._build();

  _$AttendanceCalendarScheduleCreate422Response._({required this.anyOf})
      : super._();
  @override
  AttendanceCalendarScheduleCreate422Response rebuild(
          void Function(AttendanceCalendarScheduleCreate422ResponseBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceCalendarScheduleCreate422ResponseBuilder toBuilder() =>
      AttendanceCalendarScheduleCreate422ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceCalendarScheduleCreate422Response &&
        anyOf == other.anyOf;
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
    return (newBuiltValueToStringHelper(
            r'AttendanceCalendarScheduleCreate422Response')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class AttendanceCalendarScheduleCreate422ResponseBuilder
    implements
        Builder<AttendanceCalendarScheduleCreate422Response,
            AttendanceCalendarScheduleCreate422ResponseBuilder> {
  _$AttendanceCalendarScheduleCreate422Response? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  AttendanceCalendarScheduleCreate422ResponseBuilder() {
    AttendanceCalendarScheduleCreate422Response._defaults(this);
  }

  AttendanceCalendarScheduleCreate422ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceCalendarScheduleCreate422Response other) {
    _$v = other as _$AttendanceCalendarScheduleCreate422Response;
  }

  @override
  void update(
      void Function(AttendanceCalendarScheduleCreate422ResponseBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceCalendarScheduleCreate422Response build() => _build();

  _$AttendanceCalendarScheduleCreate422Response _build() {
    final _$result = _$v ??
        _$AttendanceCalendarScheduleCreate422Response._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'AttendanceCalendarScheduleCreate422Response', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

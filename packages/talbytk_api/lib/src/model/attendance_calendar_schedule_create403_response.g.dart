// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_calendar_schedule_create403_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceCalendarScheduleCreate403ResponseMessageEnum
    _$attendanceCalendarScheduleCreate403ResponseMessageEnum_attendanceAccessDeniedPeriod =
    const AttendanceCalendarScheduleCreate403ResponseMessageEnum._(
        'attendanceAccessDeniedPeriod');

AttendanceCalendarScheduleCreate403ResponseMessageEnum
    _$attendanceCalendarScheduleCreate403ResponseMessageEnumValueOf(
        String name) {
  switch (name) {
    case 'attendanceAccessDeniedPeriod':
      return _$attendanceCalendarScheduleCreate403ResponseMessageEnum_attendanceAccessDeniedPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceCalendarScheduleCreate403ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate403ResponseMessageEnumValues = BuiltSet<
        AttendanceCalendarScheduleCreate403ResponseMessageEnum>(const <AttendanceCalendarScheduleCreate403ResponseMessageEnum>[
  _$attendanceCalendarScheduleCreate403ResponseMessageEnum_attendanceAccessDeniedPeriod,
]);

Serializer<AttendanceCalendarScheduleCreate403ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate403ResponseMessageEnumSerializer =
    _$AttendanceCalendarScheduleCreate403ResponseMessageEnumSerializer();

class _$AttendanceCalendarScheduleCreate403ResponseMessageEnumSerializer
    implements
        PrimitiveSerializer<
            AttendanceCalendarScheduleCreate403ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceAccessDeniedPeriod': 'Attendance access denied.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance access denied.': 'attendanceAccessDeniedPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceCalendarScheduleCreate403ResponseMessageEnum
  ];
  @override
  final String wireName =
      'AttendanceCalendarScheduleCreate403ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceCalendarScheduleCreate403ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceCalendarScheduleCreate403ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceCalendarScheduleCreate403ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceCalendarScheduleCreate403Response
    extends AttendanceCalendarScheduleCreate403Response {
  @override
  final AttendanceCalendarScheduleCreate403ResponseMessageEnum message;

  factory _$AttendanceCalendarScheduleCreate403Response(
          [void Function(AttendanceCalendarScheduleCreate403ResponseBuilder)?
              updates]) =>
      (AttendanceCalendarScheduleCreate403ResponseBuilder()..update(updates))
          ._build();

  _$AttendanceCalendarScheduleCreate403Response._({required this.message})
      : super._();
  @override
  AttendanceCalendarScheduleCreate403Response rebuild(
          void Function(AttendanceCalendarScheduleCreate403ResponseBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceCalendarScheduleCreate403ResponseBuilder toBuilder() =>
      AttendanceCalendarScheduleCreate403ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceCalendarScheduleCreate403Response &&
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
    return (newBuiltValueToStringHelper(
            r'AttendanceCalendarScheduleCreate403Response')
          ..add('message', message))
        .toString();
  }
}

class AttendanceCalendarScheduleCreate403ResponseBuilder
    implements
        Builder<AttendanceCalendarScheduleCreate403Response,
            AttendanceCalendarScheduleCreate403ResponseBuilder> {
  _$AttendanceCalendarScheduleCreate403Response? _$v;

  AttendanceCalendarScheduleCreate403ResponseMessageEnum? _message;
  AttendanceCalendarScheduleCreate403ResponseMessageEnum? get message =>
      _$this._message;
  set message(
          AttendanceCalendarScheduleCreate403ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceCalendarScheduleCreate403ResponseBuilder() {
    AttendanceCalendarScheduleCreate403Response._defaults(this);
  }

  AttendanceCalendarScheduleCreate403ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceCalendarScheduleCreate403Response other) {
    _$v = other as _$AttendanceCalendarScheduleCreate403Response;
  }

  @override
  void update(
      void Function(AttendanceCalendarScheduleCreate403ResponseBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceCalendarScheduleCreate403Response build() => _build();

  _$AttendanceCalendarScheduleCreate403Response _build() {
    final _$result = _$v ??
        _$AttendanceCalendarScheduleCreate403Response._(
          message: BuiltValueNullFieldError.checkNotNull(message,
              r'AttendanceCalendarScheduleCreate403Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

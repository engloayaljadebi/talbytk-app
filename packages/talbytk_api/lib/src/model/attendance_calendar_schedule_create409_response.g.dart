// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_calendar_schedule_create409_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceCalendarScheduleCreate409ResponseMessageEnum
    _$attendanceCalendarScheduleCreate409ResponseMessageEnum_calendarConflictOrOperationNotPermittedPeriod =
    const AttendanceCalendarScheduleCreate409ResponseMessageEnum._(
        'calendarConflictOrOperationNotPermittedPeriod');

AttendanceCalendarScheduleCreate409ResponseMessageEnum
    _$attendanceCalendarScheduleCreate409ResponseMessageEnumValueOf(
        String name) {
  switch (name) {
    case 'calendarConflictOrOperationNotPermittedPeriod':
      return _$attendanceCalendarScheduleCreate409ResponseMessageEnum_calendarConflictOrOperationNotPermittedPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceCalendarScheduleCreate409ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate409ResponseMessageEnumValues = BuiltSet<
        AttendanceCalendarScheduleCreate409ResponseMessageEnum>(const <AttendanceCalendarScheduleCreate409ResponseMessageEnum>[
  _$attendanceCalendarScheduleCreate409ResponseMessageEnum_calendarConflictOrOperationNotPermittedPeriod,
]);

Serializer<AttendanceCalendarScheduleCreate409ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate409ResponseMessageEnumSerializer =
    _$AttendanceCalendarScheduleCreate409ResponseMessageEnumSerializer();

class _$AttendanceCalendarScheduleCreate409ResponseMessageEnumSerializer
    implements
        PrimitiveSerializer<
            AttendanceCalendarScheduleCreate409ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'calendarConflictOrOperationNotPermittedPeriod':
        'Calendar conflict or operation not permitted.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Calendar conflict or operation not permitted.':
        'calendarConflictOrOperationNotPermittedPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceCalendarScheduleCreate409ResponseMessageEnum
  ];
  @override
  final String wireName =
      'AttendanceCalendarScheduleCreate409ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceCalendarScheduleCreate409ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceCalendarScheduleCreate409ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceCalendarScheduleCreate409ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceCalendarScheduleCreate409Response
    extends AttendanceCalendarScheduleCreate409Response {
  @override
  final AttendanceCalendarScheduleCreate409ResponseMessageEnum message;

  factory _$AttendanceCalendarScheduleCreate409Response(
          [void Function(AttendanceCalendarScheduleCreate409ResponseBuilder)?
              updates]) =>
      (AttendanceCalendarScheduleCreate409ResponseBuilder()..update(updates))
          ._build();

  _$AttendanceCalendarScheduleCreate409Response._({required this.message})
      : super._();
  @override
  AttendanceCalendarScheduleCreate409Response rebuild(
          void Function(AttendanceCalendarScheduleCreate409ResponseBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceCalendarScheduleCreate409ResponseBuilder toBuilder() =>
      AttendanceCalendarScheduleCreate409ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceCalendarScheduleCreate409Response &&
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
            r'AttendanceCalendarScheduleCreate409Response')
          ..add('message', message))
        .toString();
  }
}

class AttendanceCalendarScheduleCreate409ResponseBuilder
    implements
        Builder<AttendanceCalendarScheduleCreate409Response,
            AttendanceCalendarScheduleCreate409ResponseBuilder> {
  _$AttendanceCalendarScheduleCreate409Response? _$v;

  AttendanceCalendarScheduleCreate409ResponseMessageEnum? _message;
  AttendanceCalendarScheduleCreate409ResponseMessageEnum? get message =>
      _$this._message;
  set message(
          AttendanceCalendarScheduleCreate409ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceCalendarScheduleCreate409ResponseBuilder() {
    AttendanceCalendarScheduleCreate409Response._defaults(this);
  }

  AttendanceCalendarScheduleCreate409ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceCalendarScheduleCreate409Response other) {
    _$v = other as _$AttendanceCalendarScheduleCreate409Response;
  }

  @override
  void update(
      void Function(AttendanceCalendarScheduleCreate409ResponseBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceCalendarScheduleCreate409Response build() => _build();

  _$AttendanceCalendarScheduleCreate409Response _build() {
    final _$result = _$v ??
        _$AttendanceCalendarScheduleCreate409Response._(
          message: BuiltValueNullFieldError.checkNotNull(message,
              r'AttendanceCalendarScheduleCreate409Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

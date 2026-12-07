// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_calendar_schedule_create503_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceCalendarScheduleCreate503ResponseMessageEnum
    _$attendanceCalendarScheduleCreate503ResponseMessageEnum_attendanceCalendarUnavailablePeriod =
    const AttendanceCalendarScheduleCreate503ResponseMessageEnum._(
        'attendanceCalendarUnavailablePeriod');

AttendanceCalendarScheduleCreate503ResponseMessageEnum
    _$attendanceCalendarScheduleCreate503ResponseMessageEnumValueOf(
        String name) {
  switch (name) {
    case 'attendanceCalendarUnavailablePeriod':
      return _$attendanceCalendarScheduleCreate503ResponseMessageEnum_attendanceCalendarUnavailablePeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceCalendarScheduleCreate503ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate503ResponseMessageEnumValues = BuiltSet<
        AttendanceCalendarScheduleCreate503ResponseMessageEnum>(const <AttendanceCalendarScheduleCreate503ResponseMessageEnum>[
  _$attendanceCalendarScheduleCreate503ResponseMessageEnum_attendanceCalendarUnavailablePeriod,
]);

Serializer<AttendanceCalendarScheduleCreate503ResponseMessageEnum>
    _$attendanceCalendarScheduleCreate503ResponseMessageEnumSerializer =
    _$AttendanceCalendarScheduleCreate503ResponseMessageEnumSerializer();

class _$AttendanceCalendarScheduleCreate503ResponseMessageEnumSerializer
    implements
        PrimitiveSerializer<
            AttendanceCalendarScheduleCreate503ResponseMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'attendanceCalendarUnavailablePeriod': 'Attendance calendar unavailable.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Attendance calendar unavailable.': 'attendanceCalendarUnavailablePeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceCalendarScheduleCreate503ResponseMessageEnum
  ];
  @override
  final String wireName =
      'AttendanceCalendarScheduleCreate503ResponseMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceCalendarScheduleCreate503ResponseMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceCalendarScheduleCreate503ResponseMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceCalendarScheduleCreate503ResponseMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceCalendarScheduleCreate503Response
    extends AttendanceCalendarScheduleCreate503Response {
  @override
  final AttendanceCalendarScheduleCreate503ResponseMessageEnum message;

  factory _$AttendanceCalendarScheduleCreate503Response(
          [void Function(AttendanceCalendarScheduleCreate503ResponseBuilder)?
              updates]) =>
      (AttendanceCalendarScheduleCreate503ResponseBuilder()..update(updates))
          ._build();

  _$AttendanceCalendarScheduleCreate503Response._({required this.message})
      : super._();
  @override
  AttendanceCalendarScheduleCreate503Response rebuild(
          void Function(AttendanceCalendarScheduleCreate503ResponseBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceCalendarScheduleCreate503ResponseBuilder toBuilder() =>
      AttendanceCalendarScheduleCreate503ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceCalendarScheduleCreate503Response &&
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
            r'AttendanceCalendarScheduleCreate503Response')
          ..add('message', message))
        .toString();
  }
}

class AttendanceCalendarScheduleCreate503ResponseBuilder
    implements
        Builder<AttendanceCalendarScheduleCreate503Response,
            AttendanceCalendarScheduleCreate503ResponseBuilder> {
  _$AttendanceCalendarScheduleCreate503Response? _$v;

  AttendanceCalendarScheduleCreate503ResponseMessageEnum? _message;
  AttendanceCalendarScheduleCreate503ResponseMessageEnum? get message =>
      _$this._message;
  set message(
          AttendanceCalendarScheduleCreate503ResponseMessageEnum? message) =>
      _$this._message = message;

  AttendanceCalendarScheduleCreate503ResponseBuilder() {
    AttendanceCalendarScheduleCreate503Response._defaults(this);
  }

  AttendanceCalendarScheduleCreate503ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceCalendarScheduleCreate503Response other) {
    _$v = other as _$AttendanceCalendarScheduleCreate503Response;
  }

  @override
  void update(
      void Function(AttendanceCalendarScheduleCreate503ResponseBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceCalendarScheduleCreate503Response build() => _build();

  _$AttendanceCalendarScheduleCreate503Response _build() {
    final _$result = _$v ??
        _$AttendanceCalendarScheduleCreate503Response._(
          message: BuiltValueNullFieldError.checkNotNull(message,
              r'AttendanceCalendarScheduleCreate503Response', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

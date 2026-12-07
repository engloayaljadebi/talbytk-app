// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_calendar_schedule_create422_response_any_of.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum
    _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum_invalidCalendarDataPeriod =
    const AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum._(
        'invalidCalendarDataPeriod');

AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum
    _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumValueOf(
        String name) {
  switch (name) {
    case 'invalidCalendarDataPeriod':
      return _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum_invalidCalendarDataPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum>
    _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumValues =
    BuiltSet<
        AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum>(const <AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum>[
  _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum_invalidCalendarDataPeriod,
]);

Serializer<AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum>
    _$attendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumSerializer =
    _$AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumSerializer();

class _$AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnumSerializer
    implements
        PrimitiveSerializer<
            AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidCalendarDataPeriod': 'Invalid calendar data.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Invalid calendar data.': 'invalidCalendarDataPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum
  ];
  @override
  final String wireName =
      'AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceCalendarScheduleCreate422ResponseAnyOf
    extends AttendanceCalendarScheduleCreate422ResponseAnyOf {
  @override
  final AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum message;

  factory _$AttendanceCalendarScheduleCreate422ResponseAnyOf(
          [void Function(
                  AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder)?
              updates]) =>
      (AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder()
            ..update(updates))
          ._build();

  _$AttendanceCalendarScheduleCreate422ResponseAnyOf._({required this.message})
      : super._();
  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOf rebuild(
          void Function(AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder toBuilder() =>
      AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceCalendarScheduleCreate422ResponseAnyOf &&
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
            r'AttendanceCalendarScheduleCreate422ResponseAnyOf')
          ..add('message', message))
        .toString();
  }
}

class AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder
    implements
        Builder<AttendanceCalendarScheduleCreate422ResponseAnyOf,
            AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder> {
  _$AttendanceCalendarScheduleCreate422ResponseAnyOf? _$v;

  AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum? _message;
  AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum? get message =>
      _$this._message;
  set message(
          AttendanceCalendarScheduleCreate422ResponseAnyOfMessageEnum?
              message) =>
      _$this._message = message;

  AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder() {
    AttendanceCalendarScheduleCreate422ResponseAnyOf._defaults(this);
  }

  AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceCalendarScheduleCreate422ResponseAnyOf other) {
    _$v = other as _$AttendanceCalendarScheduleCreate422ResponseAnyOf;
  }

  @override
  void update(
      void Function(AttendanceCalendarScheduleCreate422ResponseAnyOfBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOf build() => _build();

  _$AttendanceCalendarScheduleCreate422ResponseAnyOf _build() {
    final _$result = _$v ??
        _$AttendanceCalendarScheduleCreate422ResponseAnyOf._(
          message: BuiltValueNullFieldError.checkNotNull(message,
              r'AttendanceCalendarScheduleCreate422ResponseAnyOf', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

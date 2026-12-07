// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_calendar_schedule_create422_response_any_of1.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum
    _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum_invalidOperationPeriod =
    const AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum._(
        'invalidOperationPeriod');

AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum
    _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumValueOf(
        String name) {
  switch (name) {
    case 'invalidOperationPeriod':
      return _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum_invalidOperationPeriod;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum>
    _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumValues =
    BuiltSet<
        AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum>(const <AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum>[
  _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum_invalidOperationPeriod,
]);

Serializer<AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum>
    _$attendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumSerializer =
    _$AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumSerializer();

class _$AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnumSerializer
    implements
        PrimitiveSerializer<
            AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'invalidOperationPeriod': 'Invalid operation.',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'Invalid operation.': 'invalidOperationPeriod',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum
  ];
  @override
  final String wireName =
      'AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceCalendarScheduleCreate422ResponseAnyOf1
    extends AttendanceCalendarScheduleCreate422ResponseAnyOf1 {
  @override
  final AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum message;

  factory _$AttendanceCalendarScheduleCreate422ResponseAnyOf1(
          [void Function(
                  AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder)?
              updates]) =>
      (AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder()
            ..update(updates))
          ._build();

  _$AttendanceCalendarScheduleCreate422ResponseAnyOf1._({required this.message})
      : super._();
  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOf1 rebuild(
          void Function(
                  AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder toBuilder() =>
      AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceCalendarScheduleCreate422ResponseAnyOf1 &&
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
            r'AttendanceCalendarScheduleCreate422ResponseAnyOf1')
          ..add('message', message))
        .toString();
  }
}

class AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder
    implements
        Builder<AttendanceCalendarScheduleCreate422ResponseAnyOf1,
            AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder> {
  _$AttendanceCalendarScheduleCreate422ResponseAnyOf1? _$v;

  AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum? _message;
  AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum? get message =>
      _$this._message;
  set message(
          AttendanceCalendarScheduleCreate422ResponseAnyOf1MessageEnum?
              message) =>
      _$this._message = message;

  AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder() {
    AttendanceCalendarScheduleCreate422ResponseAnyOf1._defaults(this);
  }

  AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceCalendarScheduleCreate422ResponseAnyOf1 other) {
    _$v = other as _$AttendanceCalendarScheduleCreate422ResponseAnyOf1;
  }

  @override
  void update(
      void Function(AttendanceCalendarScheduleCreate422ResponseAnyOf1Builder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceCalendarScheduleCreate422ResponseAnyOf1 build() => _build();

  _$AttendanceCalendarScheduleCreate422ResponseAnyOf1 _build() {
    final _$result = _$v ??
        _$AttendanceCalendarScheduleCreate422ResponseAnyOf1._(
          message: BuiltValueNullFieldError.checkNotNull(message,
              r'AttendanceCalendarScheduleCreate422ResponseAnyOf1', 'message'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

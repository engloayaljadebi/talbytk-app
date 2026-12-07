// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_schedule_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceScheduleCreateRequestEndDayOffsetEnum
    _$attendanceScheduleCreateRequestEndDayOffsetEnum_number0 =
    const AttendanceScheduleCreateRequestEndDayOffsetEnum._('number0');
const AttendanceScheduleCreateRequestEndDayOffsetEnum
    _$attendanceScheduleCreateRequestEndDayOffsetEnum_number1 =
    const AttendanceScheduleCreateRequestEndDayOffsetEnum._('number1');

AttendanceScheduleCreateRequestEndDayOffsetEnum
    _$attendanceScheduleCreateRequestEndDayOffsetEnumValueOf(String name) {
  switch (name) {
    case 'number0':
      return _$attendanceScheduleCreateRequestEndDayOffsetEnum_number0;
    case 'number1':
      return _$attendanceScheduleCreateRequestEndDayOffsetEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceScheduleCreateRequestEndDayOffsetEnum>
    _$attendanceScheduleCreateRequestEndDayOffsetEnumValues = BuiltSet<
        AttendanceScheduleCreateRequestEndDayOffsetEnum>(const <AttendanceScheduleCreateRequestEndDayOffsetEnum>[
  _$attendanceScheduleCreateRequestEndDayOffsetEnum_number0,
  _$attendanceScheduleCreateRequestEndDayOffsetEnum_number1,
]);

Serializer<AttendanceScheduleCreateRequestEndDayOffsetEnum>
    _$attendanceScheduleCreateRequestEndDayOffsetEnumSerializer =
    _$AttendanceScheduleCreateRequestEndDayOffsetEnumSerializer();

class _$AttendanceScheduleCreateRequestEndDayOffsetEnumSerializer
    implements
        PrimitiveSerializer<AttendanceScheduleCreateRequestEndDayOffsetEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number0': 0,
    'number1': 1,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    0: 'number0',
    1: 'number1',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceScheduleCreateRequestEndDayOffsetEnum
  ];
  @override
  final String wireName = 'AttendanceScheduleCreateRequestEndDayOffsetEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceScheduleCreateRequestEndDayOffsetEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceScheduleCreateRequestEndDayOffsetEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceScheduleCreateRequestEndDayOffsetEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceScheduleCreateRequest
    extends AttendanceScheduleCreateRequest {
  @override
  final int dayOfWeek;
  @override
  final bool isRestDay;
  @override
  final String? startsAt;
  @override
  final String? endsAt;
  @override
  final AttendanceScheduleCreateRequestEndDayOffsetEnum endDayOffset;
  @override
  final String effectiveFrom;
  @override
  final String? effectiveTo;

  factory _$AttendanceScheduleCreateRequest(
          [void Function(AttendanceScheduleCreateRequestBuilder)? updates]) =>
      (AttendanceScheduleCreateRequestBuilder()..update(updates))._build();

  _$AttendanceScheduleCreateRequest._(
      {required this.dayOfWeek,
      required this.isRestDay,
      this.startsAt,
      this.endsAt,
      required this.endDayOffset,
      required this.effectiveFrom,
      this.effectiveTo})
      : super._();
  @override
  AttendanceScheduleCreateRequest rebuild(
          void Function(AttendanceScheduleCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceScheduleCreateRequestBuilder toBuilder() =>
      AttendanceScheduleCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceScheduleCreateRequest &&
        dayOfWeek == other.dayOfWeek &&
        isRestDay == other.isRestDay &&
        startsAt == other.startsAt &&
        endsAt == other.endsAt &&
        endDayOffset == other.endDayOffset &&
        effectiveFrom == other.effectiveFrom &&
        effectiveTo == other.effectiveTo;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, dayOfWeek.hashCode);
    _$hash = $jc(_$hash, isRestDay.hashCode);
    _$hash = $jc(_$hash, startsAt.hashCode);
    _$hash = $jc(_$hash, endsAt.hashCode);
    _$hash = $jc(_$hash, endDayOffset.hashCode);
    _$hash = $jc(_$hash, effectiveFrom.hashCode);
    _$hash = $jc(_$hash, effectiveTo.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceScheduleCreateRequest')
          ..add('dayOfWeek', dayOfWeek)
          ..add('isRestDay', isRestDay)
          ..add('startsAt', startsAt)
          ..add('endsAt', endsAt)
          ..add('endDayOffset', endDayOffset)
          ..add('effectiveFrom', effectiveFrom)
          ..add('effectiveTo', effectiveTo))
        .toString();
  }
}

class AttendanceScheduleCreateRequestBuilder
    implements
        Builder<AttendanceScheduleCreateRequest,
            AttendanceScheduleCreateRequestBuilder> {
  _$AttendanceScheduleCreateRequest? _$v;

  int? _dayOfWeek;
  int? get dayOfWeek => _$this._dayOfWeek;
  set dayOfWeek(int? dayOfWeek) => _$this._dayOfWeek = dayOfWeek;

  bool? _isRestDay;
  bool? get isRestDay => _$this._isRestDay;
  set isRestDay(bool? isRestDay) => _$this._isRestDay = isRestDay;

  String? _startsAt;
  String? get startsAt => _$this._startsAt;
  set startsAt(String? startsAt) => _$this._startsAt = startsAt;

  String? _endsAt;
  String? get endsAt => _$this._endsAt;
  set endsAt(String? endsAt) => _$this._endsAt = endsAt;

  AttendanceScheduleCreateRequestEndDayOffsetEnum? _endDayOffset;
  AttendanceScheduleCreateRequestEndDayOffsetEnum? get endDayOffset =>
      _$this._endDayOffset;
  set endDayOffset(
          AttendanceScheduleCreateRequestEndDayOffsetEnum? endDayOffset) =>
      _$this._endDayOffset = endDayOffset;

  String? _effectiveFrom;
  String? get effectiveFrom => _$this._effectiveFrom;
  set effectiveFrom(String? effectiveFrom) =>
      _$this._effectiveFrom = effectiveFrom;

  String? _effectiveTo;
  String? get effectiveTo => _$this._effectiveTo;
  set effectiveTo(String? effectiveTo) => _$this._effectiveTo = effectiveTo;

  AttendanceScheduleCreateRequestBuilder() {
    AttendanceScheduleCreateRequest._defaults(this);
  }

  AttendanceScheduleCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _dayOfWeek = $v.dayOfWeek;
      _isRestDay = $v.isRestDay;
      _startsAt = $v.startsAt;
      _endsAt = $v.endsAt;
      _endDayOffset = $v.endDayOffset;
      _effectiveFrom = $v.effectiveFrom;
      _effectiveTo = $v.effectiveTo;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceScheduleCreateRequest other) {
    _$v = other as _$AttendanceScheduleCreateRequest;
  }

  @override
  void update(void Function(AttendanceScheduleCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceScheduleCreateRequest build() => _build();

  _$AttendanceScheduleCreateRequest _build() {
    final _$result = _$v ??
        _$AttendanceScheduleCreateRequest._(
          dayOfWeek: BuiltValueNullFieldError.checkNotNull(
              dayOfWeek, r'AttendanceScheduleCreateRequest', 'dayOfWeek'),
          isRestDay: BuiltValueNullFieldError.checkNotNull(
              isRestDay, r'AttendanceScheduleCreateRequest', 'isRestDay'),
          startsAt: startsAt,
          endsAt: endsAt,
          endDayOffset: BuiltValueNullFieldError.checkNotNull(
              endDayOffset, r'AttendanceScheduleCreateRequest', 'endDayOffset'),
          effectiveFrom: BuiltValueNullFieldError.checkNotNull(effectiveFrom,
              r'AttendanceScheduleCreateRequest', 'effectiveFrom'),
          effectiveTo: effectiveTo,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

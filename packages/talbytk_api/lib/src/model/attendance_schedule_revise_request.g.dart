// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_schedule_revise_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceScheduleReviseRequestEndDayOffsetEnum
    _$attendanceScheduleReviseRequestEndDayOffsetEnum_number0 =
    const AttendanceScheduleReviseRequestEndDayOffsetEnum._('number0');
const AttendanceScheduleReviseRequestEndDayOffsetEnum
    _$attendanceScheduleReviseRequestEndDayOffsetEnum_number1 =
    const AttendanceScheduleReviseRequestEndDayOffsetEnum._('number1');

AttendanceScheduleReviseRequestEndDayOffsetEnum
    _$attendanceScheduleReviseRequestEndDayOffsetEnumValueOf(String name) {
  switch (name) {
    case 'number0':
      return _$attendanceScheduleReviseRequestEndDayOffsetEnum_number0;
    case 'number1':
      return _$attendanceScheduleReviseRequestEndDayOffsetEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceScheduleReviseRequestEndDayOffsetEnum>
    _$attendanceScheduleReviseRequestEndDayOffsetEnumValues = BuiltSet<
        AttendanceScheduleReviseRequestEndDayOffsetEnum>(const <AttendanceScheduleReviseRequestEndDayOffsetEnum>[
  _$attendanceScheduleReviseRequestEndDayOffsetEnum_number0,
  _$attendanceScheduleReviseRequestEndDayOffsetEnum_number1,
]);

Serializer<AttendanceScheduleReviseRequestEndDayOffsetEnum>
    _$attendanceScheduleReviseRequestEndDayOffsetEnumSerializer =
    _$AttendanceScheduleReviseRequestEndDayOffsetEnumSerializer();

class _$AttendanceScheduleReviseRequestEndDayOffsetEnumSerializer
    implements
        PrimitiveSerializer<AttendanceScheduleReviseRequestEndDayOffsetEnum> {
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
    AttendanceScheduleReviseRequestEndDayOffsetEnum
  ];
  @override
  final String wireName = 'AttendanceScheduleReviseRequestEndDayOffsetEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceScheduleReviseRequestEndDayOffsetEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceScheduleReviseRequestEndDayOffsetEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceScheduleReviseRequestEndDayOffsetEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceScheduleReviseRequest
    extends AttendanceScheduleReviseRequest {
  @override
  final int expectedVersion;
  @override
  final bool isRestDay;
  @override
  final String? startsAt;
  @override
  final String? endsAt;
  @override
  final AttendanceScheduleReviseRequestEndDayOffsetEnum endDayOffset;
  @override
  final String effectiveFrom;

  factory _$AttendanceScheduleReviseRequest(
          [void Function(AttendanceScheduleReviseRequestBuilder)? updates]) =>
      (AttendanceScheduleReviseRequestBuilder()..update(updates))._build();

  _$AttendanceScheduleReviseRequest._(
      {required this.expectedVersion,
      required this.isRestDay,
      this.startsAt,
      this.endsAt,
      required this.endDayOffset,
      required this.effectiveFrom})
      : super._();
  @override
  AttendanceScheduleReviseRequest rebuild(
          void Function(AttendanceScheduleReviseRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceScheduleReviseRequestBuilder toBuilder() =>
      AttendanceScheduleReviseRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceScheduleReviseRequest &&
        expectedVersion == other.expectedVersion &&
        isRestDay == other.isRestDay &&
        startsAt == other.startsAt &&
        endsAt == other.endsAt &&
        endDayOffset == other.endDayOffset &&
        effectiveFrom == other.effectiveFrom;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expectedVersion.hashCode);
    _$hash = $jc(_$hash, isRestDay.hashCode);
    _$hash = $jc(_$hash, startsAt.hashCode);
    _$hash = $jc(_$hash, endsAt.hashCode);
    _$hash = $jc(_$hash, endDayOffset.hashCode);
    _$hash = $jc(_$hash, effectiveFrom.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceScheduleReviseRequest')
          ..add('expectedVersion', expectedVersion)
          ..add('isRestDay', isRestDay)
          ..add('startsAt', startsAt)
          ..add('endsAt', endsAt)
          ..add('endDayOffset', endDayOffset)
          ..add('effectiveFrom', effectiveFrom))
        .toString();
  }
}

class AttendanceScheduleReviseRequestBuilder
    implements
        Builder<AttendanceScheduleReviseRequest,
            AttendanceScheduleReviseRequestBuilder> {
  _$AttendanceScheduleReviseRequest? _$v;

  int? _expectedVersion;
  int? get expectedVersion => _$this._expectedVersion;
  set expectedVersion(int? expectedVersion) =>
      _$this._expectedVersion = expectedVersion;

  bool? _isRestDay;
  bool? get isRestDay => _$this._isRestDay;
  set isRestDay(bool? isRestDay) => _$this._isRestDay = isRestDay;

  String? _startsAt;
  String? get startsAt => _$this._startsAt;
  set startsAt(String? startsAt) => _$this._startsAt = startsAt;

  String? _endsAt;
  String? get endsAt => _$this._endsAt;
  set endsAt(String? endsAt) => _$this._endsAt = endsAt;

  AttendanceScheduleReviseRequestEndDayOffsetEnum? _endDayOffset;
  AttendanceScheduleReviseRequestEndDayOffsetEnum? get endDayOffset =>
      _$this._endDayOffset;
  set endDayOffset(
          AttendanceScheduleReviseRequestEndDayOffsetEnum? endDayOffset) =>
      _$this._endDayOffset = endDayOffset;

  String? _effectiveFrom;
  String? get effectiveFrom => _$this._effectiveFrom;
  set effectiveFrom(String? effectiveFrom) =>
      _$this._effectiveFrom = effectiveFrom;

  AttendanceScheduleReviseRequestBuilder() {
    AttendanceScheduleReviseRequest._defaults(this);
  }

  AttendanceScheduleReviseRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expectedVersion = $v.expectedVersion;
      _isRestDay = $v.isRestDay;
      _startsAt = $v.startsAt;
      _endsAt = $v.endsAt;
      _endDayOffset = $v.endDayOffset;
      _effectiveFrom = $v.effectiveFrom;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceScheduleReviseRequest other) {
    _$v = other as _$AttendanceScheduleReviseRequest;
  }

  @override
  void update(void Function(AttendanceScheduleReviseRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceScheduleReviseRequest build() => _build();

  _$AttendanceScheduleReviseRequest _build() {
    final _$result = _$v ??
        _$AttendanceScheduleReviseRequest._(
          expectedVersion: BuiltValueNullFieldError.checkNotNull(
              expectedVersion,
              r'AttendanceScheduleReviseRequest',
              'expectedVersion'),
          isRestDay: BuiltValueNullFieldError.checkNotNull(
              isRestDay, r'AttendanceScheduleReviseRequest', 'isRestDay'),
          startsAt: startsAt,
          endsAt: endsAt,
          endDayOffset: BuiltValueNullFieldError.checkNotNull(
              endDayOffset, r'AttendanceScheduleReviseRequest', 'endDayOffset'),
          effectiveFrom: BuiltValueNullFieldError.checkNotNull(effectiveFrom,
              r'AttendanceScheduleReviseRequest', 'effectiveFrom'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

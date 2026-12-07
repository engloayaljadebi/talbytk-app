// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot_schedule.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshotScheduleEndDayOffsetEnum
    _$attendanceSnapshotScheduleEndDayOffsetEnum_number0 =
    const AttendanceSnapshotScheduleEndDayOffsetEnum._('number0');
const AttendanceSnapshotScheduleEndDayOffsetEnum
    _$attendanceSnapshotScheduleEndDayOffsetEnum_number1 =
    const AttendanceSnapshotScheduleEndDayOffsetEnum._('number1');

AttendanceSnapshotScheduleEndDayOffsetEnum
    _$attendanceSnapshotScheduleEndDayOffsetEnumValueOf(String name) {
  switch (name) {
    case 'number0':
      return _$attendanceSnapshotScheduleEndDayOffsetEnum_number0;
    case 'number1':
      return _$attendanceSnapshotScheduleEndDayOffsetEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshotScheduleEndDayOffsetEnum>
    _$attendanceSnapshotScheduleEndDayOffsetEnumValues = BuiltSet<
        AttendanceSnapshotScheduleEndDayOffsetEnum>(const <AttendanceSnapshotScheduleEndDayOffsetEnum>[
  _$attendanceSnapshotScheduleEndDayOffsetEnum_number0,
  _$attendanceSnapshotScheduleEndDayOffsetEnum_number1,
]);

Serializer<AttendanceSnapshotScheduleEndDayOffsetEnum>
    _$attendanceSnapshotScheduleEndDayOffsetEnumSerializer =
    _$AttendanceSnapshotScheduleEndDayOffsetEnumSerializer();

class _$AttendanceSnapshotScheduleEndDayOffsetEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshotScheduleEndDayOffsetEnum> {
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
    AttendanceSnapshotScheduleEndDayOffsetEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshotScheduleEndDayOffsetEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshotScheduleEndDayOffsetEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshotScheduleEndDayOffsetEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshotScheduleEndDayOffsetEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshotSchedule extends AttendanceSnapshotSchedule {
  @override
  final String id;
  @override
  final String businessMembershipId;
  @override
  final String businessLocationId;
  @override
  final int dayOfWeek;
  @override
  final bool isRestDay;
  @override
  final String? startsAt;
  @override
  final String? endsAt;
  @override
  final AttendanceSnapshotScheduleEndDayOffsetEnum endDayOffset;
  @override
  final String effectiveFrom;
  @override
  final String? effectiveTo;
  @override
  final int version;
  @override
  final String? createdAt;
  @override
  final String? updatedAt;

  factory _$AttendanceSnapshotSchedule(
          [void Function(AttendanceSnapshotScheduleBuilder)? updates]) =>
      (AttendanceSnapshotScheduleBuilder()..update(updates))._build();

  _$AttendanceSnapshotSchedule._(
      {required this.id,
      required this.businessMembershipId,
      required this.businessLocationId,
      required this.dayOfWeek,
      required this.isRestDay,
      this.startsAt,
      this.endsAt,
      required this.endDayOffset,
      required this.effectiveFrom,
      this.effectiveTo,
      required this.version,
      this.createdAt,
      this.updatedAt})
      : super._();
  @override
  AttendanceSnapshotSchedule rebuild(
          void Function(AttendanceSnapshotScheduleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshotScheduleBuilder toBuilder() =>
      AttendanceSnapshotScheduleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshotSchedule &&
        id == other.id &&
        businessMembershipId == other.businessMembershipId &&
        businessLocationId == other.businessLocationId &&
        dayOfWeek == other.dayOfWeek &&
        isRestDay == other.isRestDay &&
        startsAt == other.startsAt &&
        endsAt == other.endsAt &&
        endDayOffset == other.endDayOffset &&
        effectiveFrom == other.effectiveFrom &&
        effectiveTo == other.effectiveTo &&
        version == other.version &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, businessMembershipId.hashCode);
    _$hash = $jc(_$hash, businessLocationId.hashCode);
    _$hash = $jc(_$hash, dayOfWeek.hashCode);
    _$hash = $jc(_$hash, isRestDay.hashCode);
    _$hash = $jc(_$hash, startsAt.hashCode);
    _$hash = $jc(_$hash, endsAt.hashCode);
    _$hash = $jc(_$hash, endDayOffset.hashCode);
    _$hash = $jc(_$hash, effectiveFrom.hashCode);
    _$hash = $jc(_$hash, effectiveTo.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceSnapshotSchedule')
          ..add('id', id)
          ..add('businessMembershipId', businessMembershipId)
          ..add('businessLocationId', businessLocationId)
          ..add('dayOfWeek', dayOfWeek)
          ..add('isRestDay', isRestDay)
          ..add('startsAt', startsAt)
          ..add('endsAt', endsAt)
          ..add('endDayOffset', endDayOffset)
          ..add('effectiveFrom', effectiveFrom)
          ..add('effectiveTo', effectiveTo)
          ..add('version', version)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class AttendanceSnapshotScheduleBuilder
    implements
        Builder<AttendanceSnapshotSchedule, AttendanceSnapshotScheduleBuilder> {
  _$AttendanceSnapshotSchedule? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _businessMembershipId;
  String? get businessMembershipId => _$this._businessMembershipId;
  set businessMembershipId(String? businessMembershipId) =>
      _$this._businessMembershipId = businessMembershipId;

  String? _businessLocationId;
  String? get businessLocationId => _$this._businessLocationId;
  set businessLocationId(String? businessLocationId) =>
      _$this._businessLocationId = businessLocationId;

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

  AttendanceSnapshotScheduleEndDayOffsetEnum? _endDayOffset;
  AttendanceSnapshotScheduleEndDayOffsetEnum? get endDayOffset =>
      _$this._endDayOffset;
  set endDayOffset(AttendanceSnapshotScheduleEndDayOffsetEnum? endDayOffset) =>
      _$this._endDayOffset = endDayOffset;

  String? _effectiveFrom;
  String? get effectiveFrom => _$this._effectiveFrom;
  set effectiveFrom(String? effectiveFrom) =>
      _$this._effectiveFrom = effectiveFrom;

  String? _effectiveTo;
  String? get effectiveTo => _$this._effectiveTo;
  set effectiveTo(String? effectiveTo) => _$this._effectiveTo = effectiveTo;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  String? _createdAt;
  String? get createdAt => _$this._createdAt;
  set createdAt(String? createdAt) => _$this._createdAt = createdAt;

  String? _updatedAt;
  String? get updatedAt => _$this._updatedAt;
  set updatedAt(String? updatedAt) => _$this._updatedAt = updatedAt;

  AttendanceSnapshotScheduleBuilder() {
    AttendanceSnapshotSchedule._defaults(this);
  }

  AttendanceSnapshotScheduleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _businessMembershipId = $v.businessMembershipId;
      _businessLocationId = $v.businessLocationId;
      _dayOfWeek = $v.dayOfWeek;
      _isRestDay = $v.isRestDay;
      _startsAt = $v.startsAt;
      _endsAt = $v.endsAt;
      _endDayOffset = $v.endDayOffset;
      _effectiveFrom = $v.effectiveFrom;
      _effectiveTo = $v.effectiveTo;
      _version = $v.version;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshotSchedule other) {
    _$v = other as _$AttendanceSnapshotSchedule;
  }

  @override
  void update(void Function(AttendanceSnapshotScheduleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshotSchedule build() => _build();

  _$AttendanceSnapshotSchedule _build() {
    final _$result = _$v ??
        _$AttendanceSnapshotSchedule._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AttendanceSnapshotSchedule', 'id'),
          businessMembershipId: BuiltValueNullFieldError.checkNotNull(
              businessMembershipId,
              r'AttendanceSnapshotSchedule',
              'businessMembershipId'),
          businessLocationId: BuiltValueNullFieldError.checkNotNull(
              businessLocationId,
              r'AttendanceSnapshotSchedule',
              'businessLocationId'),
          dayOfWeek: BuiltValueNullFieldError.checkNotNull(
              dayOfWeek, r'AttendanceSnapshotSchedule', 'dayOfWeek'),
          isRestDay: BuiltValueNullFieldError.checkNotNull(
              isRestDay, r'AttendanceSnapshotSchedule', 'isRestDay'),
          startsAt: startsAt,
          endsAt: endsAt,
          endDayOffset: BuiltValueNullFieldError.checkNotNull(
              endDayOffset, r'AttendanceSnapshotSchedule', 'endDayOffset'),
          effectiveFrom: BuiltValueNullFieldError.checkNotNull(
              effectiveFrom, r'AttendanceSnapshotSchedule', 'effectiveFrom'),
          effectiveTo: effectiveTo,
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AttendanceSnapshotSchedule', 'version'),
          createdAt: createdAt,
          updatedAt: updatedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

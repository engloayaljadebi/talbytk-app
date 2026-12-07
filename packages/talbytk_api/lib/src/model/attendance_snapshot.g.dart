// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshotSchemaVersionEnum
    _$attendanceSnapshotSchemaVersionEnum_number1 =
    const AttendanceSnapshotSchemaVersionEnum._('number1');

AttendanceSnapshotSchemaVersionEnum
    _$attendanceSnapshotSchemaVersionEnumValueOf(String name) {
  switch (name) {
    case 'number1':
      return _$attendanceSnapshotSchemaVersionEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshotSchemaVersionEnum>
    _$attendanceSnapshotSchemaVersionEnumValues = BuiltSet<
        AttendanceSnapshotSchemaVersionEnum>(const <AttendanceSnapshotSchemaVersionEnum>[
  _$attendanceSnapshotSchemaVersionEnum_number1,
]);

Serializer<AttendanceSnapshotSchemaVersionEnum>
    _$attendanceSnapshotSchemaVersionEnumSerializer =
    _$AttendanceSnapshotSchemaVersionEnumSerializer();

class _$AttendanceSnapshotSchemaVersionEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshotSchemaVersionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1': 1,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1: 'number1',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshotSchemaVersionEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshotSchemaVersionEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceSnapshotSchemaVersionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshotSchemaVersionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshotSchemaVersionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshot extends AttendanceSnapshot {
  @override
  final AttendanceSnapshotSchemaVersionEnum schemaVersion;
  @override
  final bool complete;
  @override
  final String businessId;
  @override
  final String ownerUserId;
  @override
  final String generatedAt;
  @override
  final String actorMembershipId;
  @override
  final String expiresAt;
  @override
  final AttendanceSnapshotLocation location;
  @override
  final BuiltList<AttendanceSnapshotMembership> memberships;
  @override
  final BuiltList<AttendanceSnapshotSchedule> schedules;
  @override
  final BuiltList<AttendanceSnapshotLeave> leaves;

  factory _$AttendanceSnapshot(
          [void Function(AttendanceSnapshotBuilder)? updates]) =>
      (AttendanceSnapshotBuilder()..update(updates))._build();

  _$AttendanceSnapshot._(
      {required this.schemaVersion,
      required this.complete,
      required this.businessId,
      required this.ownerUserId,
      required this.generatedAt,
      required this.actorMembershipId,
      required this.expiresAt,
      required this.location,
      required this.memberships,
      required this.schedules,
      required this.leaves})
      : super._();
  @override
  AttendanceSnapshot rebuild(
          void Function(AttendanceSnapshotBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshotBuilder toBuilder() =>
      AttendanceSnapshotBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshot &&
        schemaVersion == other.schemaVersion &&
        complete == other.complete &&
        businessId == other.businessId &&
        ownerUserId == other.ownerUserId &&
        generatedAt == other.generatedAt &&
        actorMembershipId == other.actorMembershipId &&
        expiresAt == other.expiresAt &&
        location == other.location &&
        memberships == other.memberships &&
        schedules == other.schedules &&
        leaves == other.leaves;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, schemaVersion.hashCode);
    _$hash = $jc(_$hash, complete.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, ownerUserId.hashCode);
    _$hash = $jc(_$hash, generatedAt.hashCode);
    _$hash = $jc(_$hash, actorMembershipId.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, memberships.hashCode);
    _$hash = $jc(_$hash, schedules.hashCode);
    _$hash = $jc(_$hash, leaves.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceSnapshot')
          ..add('schemaVersion', schemaVersion)
          ..add('complete', complete)
          ..add('businessId', businessId)
          ..add('ownerUserId', ownerUserId)
          ..add('generatedAt', generatedAt)
          ..add('actorMembershipId', actorMembershipId)
          ..add('expiresAt', expiresAt)
          ..add('location', location)
          ..add('memberships', memberships)
          ..add('schedules', schedules)
          ..add('leaves', leaves))
        .toString();
  }
}

class AttendanceSnapshotBuilder
    implements Builder<AttendanceSnapshot, AttendanceSnapshotBuilder> {
  _$AttendanceSnapshot? _$v;

  AttendanceSnapshotSchemaVersionEnum? _schemaVersion;
  AttendanceSnapshotSchemaVersionEnum? get schemaVersion =>
      _$this._schemaVersion;
  set schemaVersion(AttendanceSnapshotSchemaVersionEnum? schemaVersion) =>
      _$this._schemaVersion = schemaVersion;

  bool? _complete;
  bool? get complete => _$this._complete;
  set complete(bool? complete) => _$this._complete = complete;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  String? _ownerUserId;
  String? get ownerUserId => _$this._ownerUserId;
  set ownerUserId(String? ownerUserId) => _$this._ownerUserId = ownerUserId;

  String? _generatedAt;
  String? get generatedAt => _$this._generatedAt;
  set generatedAt(String? generatedAt) => _$this._generatedAt = generatedAt;

  String? _actorMembershipId;
  String? get actorMembershipId => _$this._actorMembershipId;
  set actorMembershipId(String? actorMembershipId) =>
      _$this._actorMembershipId = actorMembershipId;

  String? _expiresAt;
  String? get expiresAt => _$this._expiresAt;
  set expiresAt(String? expiresAt) => _$this._expiresAt = expiresAt;

  AttendanceSnapshotLocationBuilder? _location;
  AttendanceSnapshotLocationBuilder get location =>
      _$this._location ??= AttendanceSnapshotLocationBuilder();
  set location(AttendanceSnapshotLocationBuilder? location) =>
      _$this._location = location;

  ListBuilder<AttendanceSnapshotMembership>? _memberships;
  ListBuilder<AttendanceSnapshotMembership> get memberships =>
      _$this._memberships ??= ListBuilder<AttendanceSnapshotMembership>();
  set memberships(ListBuilder<AttendanceSnapshotMembership>? memberships) =>
      _$this._memberships = memberships;

  ListBuilder<AttendanceSnapshotSchedule>? _schedules;
  ListBuilder<AttendanceSnapshotSchedule> get schedules =>
      _$this._schedules ??= ListBuilder<AttendanceSnapshotSchedule>();
  set schedules(ListBuilder<AttendanceSnapshotSchedule>? schedules) =>
      _$this._schedules = schedules;

  ListBuilder<AttendanceSnapshotLeave>? _leaves;
  ListBuilder<AttendanceSnapshotLeave> get leaves =>
      _$this._leaves ??= ListBuilder<AttendanceSnapshotLeave>();
  set leaves(ListBuilder<AttendanceSnapshotLeave>? leaves) =>
      _$this._leaves = leaves;

  AttendanceSnapshotBuilder() {
    AttendanceSnapshot._defaults(this);
  }

  AttendanceSnapshotBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _schemaVersion = $v.schemaVersion;
      _complete = $v.complete;
      _businessId = $v.businessId;
      _ownerUserId = $v.ownerUserId;
      _generatedAt = $v.generatedAt;
      _actorMembershipId = $v.actorMembershipId;
      _expiresAt = $v.expiresAt;
      _location = $v.location.toBuilder();
      _memberships = $v.memberships.toBuilder();
      _schedules = $v.schedules.toBuilder();
      _leaves = $v.leaves.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshot other) {
    _$v = other as _$AttendanceSnapshot;
  }

  @override
  void update(void Function(AttendanceSnapshotBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshot build() => _build();

  _$AttendanceSnapshot _build() {
    _$AttendanceSnapshot _$result;
    try {
      _$result = _$v ??
          _$AttendanceSnapshot._(
            schemaVersion: BuiltValueNullFieldError.checkNotNull(
                schemaVersion, r'AttendanceSnapshot', 'schemaVersion'),
            complete: BuiltValueNullFieldError.checkNotNull(
                complete, r'AttendanceSnapshot', 'complete'),
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'AttendanceSnapshot', 'businessId'),
            ownerUserId: BuiltValueNullFieldError.checkNotNull(
                ownerUserId, r'AttendanceSnapshot', 'ownerUserId'),
            generatedAt: BuiltValueNullFieldError.checkNotNull(
                generatedAt, r'AttendanceSnapshot', 'generatedAt'),
            actorMembershipId: BuiltValueNullFieldError.checkNotNull(
                actorMembershipId, r'AttendanceSnapshot', 'actorMembershipId'),
            expiresAt: BuiltValueNullFieldError.checkNotNull(
                expiresAt, r'AttendanceSnapshot', 'expiresAt'),
            location: location.build(),
            memberships: memberships.build(),
            schedules: schedules.build(),
            leaves: leaves.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'location';
        location.build();
        _$failedField = 'memberships';
        memberships.build();
        _$failedField = 'schedules';
        schedules.build();
        _$failedField = 'leaves';
        leaves.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AttendanceSnapshot', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

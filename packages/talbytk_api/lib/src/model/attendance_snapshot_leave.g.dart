// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot_leave.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshotLeaveTypeEnum _$attendanceSnapshotLeaveTypeEnum_annual =
    const AttendanceSnapshotLeaveTypeEnum._('annual');
const AttendanceSnapshotLeaveTypeEnum _$attendanceSnapshotLeaveTypeEnum_sick =
    const AttendanceSnapshotLeaveTypeEnum._('sick');
const AttendanceSnapshotLeaveTypeEnum _$attendanceSnapshotLeaveTypeEnum_unpaid =
    const AttendanceSnapshotLeaveTypeEnum._('unpaid');
const AttendanceSnapshotLeaveTypeEnum _$attendanceSnapshotLeaveTypeEnum_other =
    const AttendanceSnapshotLeaveTypeEnum._('other');

AttendanceSnapshotLeaveTypeEnum _$attendanceSnapshotLeaveTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'annual':
      return _$attendanceSnapshotLeaveTypeEnum_annual;
    case 'sick':
      return _$attendanceSnapshotLeaveTypeEnum_sick;
    case 'unpaid':
      return _$attendanceSnapshotLeaveTypeEnum_unpaid;
    case 'other':
      return _$attendanceSnapshotLeaveTypeEnum_other;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshotLeaveTypeEnum>
    _$attendanceSnapshotLeaveTypeEnumValues = BuiltSet<
        AttendanceSnapshotLeaveTypeEnum>(const <AttendanceSnapshotLeaveTypeEnum>[
  _$attendanceSnapshotLeaveTypeEnum_annual,
  _$attendanceSnapshotLeaveTypeEnum_sick,
  _$attendanceSnapshotLeaveTypeEnum_unpaid,
  _$attendanceSnapshotLeaveTypeEnum_other,
]);

Serializer<AttendanceSnapshotLeaveTypeEnum>
    _$attendanceSnapshotLeaveTypeEnumSerializer =
    _$AttendanceSnapshotLeaveTypeEnumSerializer();

class _$AttendanceSnapshotLeaveTypeEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshotLeaveTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'annual': 'annual',
    'sick': 'sick',
    'unpaid': 'unpaid',
    'other': 'other',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'annual': 'annual',
    'sick': 'sick',
    'unpaid': 'unpaid',
    'other': 'other',
  };

  @override
  final Iterable<Type> types = const <Type>[AttendanceSnapshotLeaveTypeEnum];
  @override
  final String wireName = 'AttendanceSnapshotLeaveTypeEnum';

  @override
  Object serialize(
          Serializers serializers, AttendanceSnapshotLeaveTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshotLeaveTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshotLeaveTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshotLeave extends AttendanceSnapshotLeave {
  @override
  final String id;
  @override
  final String businessMembershipId;
  @override
  final AttendanceSnapshotLeaveTypeEnum type;
  @override
  final String startsOn;
  @override
  final String endsOn;
  @override
  final String? reason;
  @override
  final String? recordedByUserId;
  @override
  final int version;
  @override
  final String? createdAt;
  @override
  final String? updatedAt;
  @override
  final String? deletedAt;

  factory _$AttendanceSnapshotLeave(
          [void Function(AttendanceSnapshotLeaveBuilder)? updates]) =>
      (AttendanceSnapshotLeaveBuilder()..update(updates))._build();

  _$AttendanceSnapshotLeave._(
      {required this.id,
      required this.businessMembershipId,
      required this.type,
      required this.startsOn,
      required this.endsOn,
      this.reason,
      this.recordedByUserId,
      required this.version,
      this.createdAt,
      this.updatedAt,
      this.deletedAt})
      : super._();
  @override
  AttendanceSnapshotLeave rebuild(
          void Function(AttendanceSnapshotLeaveBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshotLeaveBuilder toBuilder() =>
      AttendanceSnapshotLeaveBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshotLeave &&
        id == other.id &&
        businessMembershipId == other.businessMembershipId &&
        type == other.type &&
        startsOn == other.startsOn &&
        endsOn == other.endsOn &&
        reason == other.reason &&
        recordedByUserId == other.recordedByUserId &&
        version == other.version &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        deletedAt == other.deletedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, businessMembershipId.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, startsOn.hashCode);
    _$hash = $jc(_$hash, endsOn.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, recordedByUserId.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, deletedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceSnapshotLeave')
          ..add('id', id)
          ..add('businessMembershipId', businessMembershipId)
          ..add('type', type)
          ..add('startsOn', startsOn)
          ..add('endsOn', endsOn)
          ..add('reason', reason)
          ..add('recordedByUserId', recordedByUserId)
          ..add('version', version)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('deletedAt', deletedAt))
        .toString();
  }
}

class AttendanceSnapshotLeaveBuilder
    implements
        Builder<AttendanceSnapshotLeave, AttendanceSnapshotLeaveBuilder> {
  _$AttendanceSnapshotLeave? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _businessMembershipId;
  String? get businessMembershipId => _$this._businessMembershipId;
  set businessMembershipId(String? businessMembershipId) =>
      _$this._businessMembershipId = businessMembershipId;

  AttendanceSnapshotLeaveTypeEnum? _type;
  AttendanceSnapshotLeaveTypeEnum? get type => _$this._type;
  set type(AttendanceSnapshotLeaveTypeEnum? type) => _$this._type = type;

  String? _startsOn;
  String? get startsOn => _$this._startsOn;
  set startsOn(String? startsOn) => _$this._startsOn = startsOn;

  String? _endsOn;
  String? get endsOn => _$this._endsOn;
  set endsOn(String? endsOn) => _$this._endsOn = endsOn;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  String? _recordedByUserId;
  String? get recordedByUserId => _$this._recordedByUserId;
  set recordedByUserId(String? recordedByUserId) =>
      _$this._recordedByUserId = recordedByUserId;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  String? _createdAt;
  String? get createdAt => _$this._createdAt;
  set createdAt(String? createdAt) => _$this._createdAt = createdAt;

  String? _updatedAt;
  String? get updatedAt => _$this._updatedAt;
  set updatedAt(String? updatedAt) => _$this._updatedAt = updatedAt;

  String? _deletedAt;
  String? get deletedAt => _$this._deletedAt;
  set deletedAt(String? deletedAt) => _$this._deletedAt = deletedAt;

  AttendanceSnapshotLeaveBuilder() {
    AttendanceSnapshotLeave._defaults(this);
  }

  AttendanceSnapshotLeaveBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _businessMembershipId = $v.businessMembershipId;
      _type = $v.type;
      _startsOn = $v.startsOn;
      _endsOn = $v.endsOn;
      _reason = $v.reason;
      _recordedByUserId = $v.recordedByUserId;
      _version = $v.version;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _deletedAt = $v.deletedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshotLeave other) {
    _$v = other as _$AttendanceSnapshotLeave;
  }

  @override
  void update(void Function(AttendanceSnapshotLeaveBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshotLeave build() => _build();

  _$AttendanceSnapshotLeave _build() {
    final _$result = _$v ??
        _$AttendanceSnapshotLeave._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AttendanceSnapshotLeave', 'id'),
          businessMembershipId: BuiltValueNullFieldError.checkNotNull(
              businessMembershipId,
              r'AttendanceSnapshotLeave',
              'businessMembershipId'),
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'AttendanceSnapshotLeave', 'type'),
          startsOn: BuiltValueNullFieldError.checkNotNull(
              startsOn, r'AttendanceSnapshotLeave', 'startsOn'),
          endsOn: BuiltValueNullFieldError.checkNotNull(
              endsOn, r'AttendanceSnapshotLeave', 'endsOn'),
          reason: reason,
          recordedByUserId: recordedByUserId,
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AttendanceSnapshotLeave', 'version'),
          createdAt: createdAt,
          updatedAt: updatedAt,
          deletedAt: deletedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

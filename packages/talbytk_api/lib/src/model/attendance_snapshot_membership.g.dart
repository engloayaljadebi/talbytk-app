// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_snapshot_membership.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendanceSnapshotMembershipStatusEnum
    _$attendanceSnapshotMembershipStatusEnum_active =
    const AttendanceSnapshotMembershipStatusEnum._('active');

AttendanceSnapshotMembershipStatusEnum
    _$attendanceSnapshotMembershipStatusEnumValueOf(String name) {
  switch (name) {
    case 'active':
      return _$attendanceSnapshotMembershipStatusEnum_active;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendanceSnapshotMembershipStatusEnum>
    _$attendanceSnapshotMembershipStatusEnumValues = BuiltSet<
        AttendanceSnapshotMembershipStatusEnum>(const <AttendanceSnapshotMembershipStatusEnum>[
  _$attendanceSnapshotMembershipStatusEnum_active,
]);

Serializer<AttendanceSnapshotMembershipStatusEnum>
    _$attendanceSnapshotMembershipStatusEnumSerializer =
    _$AttendanceSnapshotMembershipStatusEnumSerializer();

class _$AttendanceSnapshotMembershipStatusEnumSerializer
    implements PrimitiveSerializer<AttendanceSnapshotMembershipStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'active': 'active',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'active': 'active',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendanceSnapshotMembershipStatusEnum
  ];
  @override
  final String wireName = 'AttendanceSnapshotMembershipStatusEnum';

  @override
  Object serialize(Serializers serializers,
          AttendanceSnapshotMembershipStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendanceSnapshotMembershipStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendanceSnapshotMembershipStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendanceSnapshotMembership extends AttendanceSnapshotMembership {
  @override
  final String businessMembershipId;
  @override
  final String userId;
  @override
  final String businessId;
  @override
  final AttendanceSnapshotMembershipStatusEnum status;
  @override
  final String? displayName;
  @override
  final String? username;
  @override
  final String joinedAt;
  @override
  final int attendancePinVersion;
  @override
  final bool pinEnrolled;
  @override
  final BuiltList<String> roleCodes;

  factory _$AttendanceSnapshotMembership(
          [void Function(AttendanceSnapshotMembershipBuilder)? updates]) =>
      (AttendanceSnapshotMembershipBuilder()..update(updates))._build();

  _$AttendanceSnapshotMembership._(
      {required this.businessMembershipId,
      required this.userId,
      required this.businessId,
      required this.status,
      this.displayName,
      this.username,
      required this.joinedAt,
      required this.attendancePinVersion,
      required this.pinEnrolled,
      required this.roleCodes})
      : super._();
  @override
  AttendanceSnapshotMembership rebuild(
          void Function(AttendanceSnapshotMembershipBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendanceSnapshotMembershipBuilder toBuilder() =>
      AttendanceSnapshotMembershipBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendanceSnapshotMembership &&
        businessMembershipId == other.businessMembershipId &&
        userId == other.userId &&
        businessId == other.businessId &&
        status == other.status &&
        displayName == other.displayName &&
        username == other.username &&
        joinedAt == other.joinedAt &&
        attendancePinVersion == other.attendancePinVersion &&
        pinEnrolled == other.pinEnrolled &&
        roleCodes == other.roleCodes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessMembershipId.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jc(_$hash, joinedAt.hashCode);
    _$hash = $jc(_$hash, attendancePinVersion.hashCode);
    _$hash = $jc(_$hash, pinEnrolled.hashCode);
    _$hash = $jc(_$hash, roleCodes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendanceSnapshotMembership')
          ..add('businessMembershipId', businessMembershipId)
          ..add('userId', userId)
          ..add('businessId', businessId)
          ..add('status', status)
          ..add('displayName', displayName)
          ..add('username', username)
          ..add('joinedAt', joinedAt)
          ..add('attendancePinVersion', attendancePinVersion)
          ..add('pinEnrolled', pinEnrolled)
          ..add('roleCodes', roleCodes))
        .toString();
  }
}

class AttendanceSnapshotMembershipBuilder
    implements
        Builder<AttendanceSnapshotMembership,
            AttendanceSnapshotMembershipBuilder> {
  _$AttendanceSnapshotMembership? _$v;

  String? _businessMembershipId;
  String? get businessMembershipId => _$this._businessMembershipId;
  set businessMembershipId(String? businessMembershipId) =>
      _$this._businessMembershipId = businessMembershipId;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  AttendanceSnapshotMembershipStatusEnum? _status;
  AttendanceSnapshotMembershipStatusEnum? get status => _$this._status;
  set status(AttendanceSnapshotMembershipStatusEnum? status) =>
      _$this._status = status;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _username;
  String? get username => _$this._username;
  set username(String? username) => _$this._username = username;

  String? _joinedAt;
  String? get joinedAt => _$this._joinedAt;
  set joinedAt(String? joinedAt) => _$this._joinedAt = joinedAt;

  int? _attendancePinVersion;
  int? get attendancePinVersion => _$this._attendancePinVersion;
  set attendancePinVersion(int? attendancePinVersion) =>
      _$this._attendancePinVersion = attendancePinVersion;

  bool? _pinEnrolled;
  bool? get pinEnrolled => _$this._pinEnrolled;
  set pinEnrolled(bool? pinEnrolled) => _$this._pinEnrolled = pinEnrolled;

  ListBuilder<String>? _roleCodes;
  ListBuilder<String> get roleCodes =>
      _$this._roleCodes ??= ListBuilder<String>();
  set roleCodes(ListBuilder<String>? roleCodes) =>
      _$this._roleCodes = roleCodes;

  AttendanceSnapshotMembershipBuilder() {
    AttendanceSnapshotMembership._defaults(this);
  }

  AttendanceSnapshotMembershipBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessMembershipId = $v.businessMembershipId;
      _userId = $v.userId;
      _businessId = $v.businessId;
      _status = $v.status;
      _displayName = $v.displayName;
      _username = $v.username;
      _joinedAt = $v.joinedAt;
      _attendancePinVersion = $v.attendancePinVersion;
      _pinEnrolled = $v.pinEnrolled;
      _roleCodes = $v.roleCodes.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendanceSnapshotMembership other) {
    _$v = other as _$AttendanceSnapshotMembership;
  }

  @override
  void update(void Function(AttendanceSnapshotMembershipBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendanceSnapshotMembership build() => _build();

  _$AttendanceSnapshotMembership _build() {
    _$AttendanceSnapshotMembership _$result;
    try {
      _$result = _$v ??
          _$AttendanceSnapshotMembership._(
            businessMembershipId: BuiltValueNullFieldError.checkNotNull(
                businessMembershipId,
                r'AttendanceSnapshotMembership',
                'businessMembershipId'),
            userId: BuiltValueNullFieldError.checkNotNull(
                userId, r'AttendanceSnapshotMembership', 'userId'),
            businessId: BuiltValueNullFieldError.checkNotNull(
                businessId, r'AttendanceSnapshotMembership', 'businessId'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'AttendanceSnapshotMembership', 'status'),
            displayName: displayName,
            username: username,
            joinedAt: BuiltValueNullFieldError.checkNotNull(
                joinedAt, r'AttendanceSnapshotMembership', 'joinedAt'),
            attendancePinVersion: BuiltValueNullFieldError.checkNotNull(
                attendancePinVersion,
                r'AttendanceSnapshotMembership',
                'attendancePinVersion'),
            pinEnrolled: BuiltValueNullFieldError.checkNotNull(
                pinEnrolled, r'AttendanceSnapshotMembership', 'pinEnrolled'),
            roleCodes: roleCodes.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roleCodes';
        roleCodes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AttendanceSnapshotMembership', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

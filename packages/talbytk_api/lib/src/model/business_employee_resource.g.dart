// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_employee_resource.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BusinessEmployeeResource extends BusinessEmployeeResource {
  @override
  final String businessMembershipId;
  @override
  final String userId;
  @override
  final String businessId;
  @override
  final String username;
  @override
  final String displayName;
  @override
  final String status;
  @override
  final String roleCode;
  @override
  final String? joinedAt;

  factory _$BusinessEmployeeResource(
          [void Function(BusinessEmployeeResourceBuilder)? updates]) =>
      (BusinessEmployeeResourceBuilder()..update(updates))._build();

  _$BusinessEmployeeResource._(
      {required this.businessMembershipId,
      required this.userId,
      required this.businessId,
      required this.username,
      required this.displayName,
      required this.status,
      required this.roleCode,
      this.joinedAt})
      : super._();
  @override
  BusinessEmployeeResource rebuild(
          void Function(BusinessEmployeeResourceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BusinessEmployeeResourceBuilder toBuilder() =>
      BusinessEmployeeResourceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BusinessEmployeeResource &&
        businessMembershipId == other.businessMembershipId &&
        userId == other.userId &&
        businessId == other.businessId &&
        username == other.username &&
        displayName == other.displayName &&
        status == other.status &&
        roleCode == other.roleCode &&
        joinedAt == other.joinedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, businessMembershipId.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, roleCode.hashCode);
    _$hash = $jc(_$hash, joinedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BusinessEmployeeResource')
          ..add('businessMembershipId', businessMembershipId)
          ..add('userId', userId)
          ..add('businessId', businessId)
          ..add('username', username)
          ..add('displayName', displayName)
          ..add('status', status)
          ..add('roleCode', roleCode)
          ..add('joinedAt', joinedAt))
        .toString();
  }
}

class BusinessEmployeeResourceBuilder
    implements
        Builder<BusinessEmployeeResource, BusinessEmployeeResourceBuilder> {
  _$BusinessEmployeeResource? _$v;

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

  String? _username;
  String? get username => _$this._username;
  set username(String? username) => _$this._username = username;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  String? _roleCode;
  String? get roleCode => _$this._roleCode;
  set roleCode(String? roleCode) => _$this._roleCode = roleCode;

  String? _joinedAt;
  String? get joinedAt => _$this._joinedAt;
  set joinedAt(String? joinedAt) => _$this._joinedAt = joinedAt;

  BusinessEmployeeResourceBuilder() {
    BusinessEmployeeResource._defaults(this);
  }

  BusinessEmployeeResourceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _businessMembershipId = $v.businessMembershipId;
      _userId = $v.userId;
      _businessId = $v.businessId;
      _username = $v.username;
      _displayName = $v.displayName;
      _status = $v.status;
      _roleCode = $v.roleCode;
      _joinedAt = $v.joinedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BusinessEmployeeResource other) {
    _$v = other as _$BusinessEmployeeResource;
  }

  @override
  void update(void Function(BusinessEmployeeResourceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BusinessEmployeeResource build() => _build();

  _$BusinessEmployeeResource _build() {
    final _$result = _$v ??
        _$BusinessEmployeeResource._(
          businessMembershipId: BuiltValueNullFieldError.checkNotNull(
              businessMembershipId,
              r'BusinessEmployeeResource',
              'businessMembershipId'),
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'BusinessEmployeeResource', 'userId'),
          businessId: BuiltValueNullFieldError.checkNotNull(
              businessId, r'BusinessEmployeeResource', 'businessId'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'BusinessEmployeeResource', 'username'),
          displayName: BuiltValueNullFieldError.checkNotNull(
              displayName, r'BusinessEmployeeResource', 'displayName'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'BusinessEmployeeResource', 'status'),
          roleCode: BuiltValueNullFieldError.checkNotNull(
              roleCode, r'BusinessEmployeeResource', 'roleCode'),
          joinedAt: joinedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

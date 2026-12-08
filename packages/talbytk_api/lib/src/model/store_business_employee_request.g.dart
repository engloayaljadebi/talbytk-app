// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_business_employee_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StoreBusinessEmployeeRequestRoleCodeEnum
    _$storeBusinessEmployeeRequestRoleCodeEnum_staff =
    const StoreBusinessEmployeeRequestRoleCodeEnum._('staff');
const StoreBusinessEmployeeRequestRoleCodeEnum
    _$storeBusinessEmployeeRequestRoleCodeEnum_manager =
    const StoreBusinessEmployeeRequestRoleCodeEnum._('manager');

StoreBusinessEmployeeRequestRoleCodeEnum
    _$storeBusinessEmployeeRequestRoleCodeEnumValueOf(String name) {
  switch (name) {
    case 'staff':
      return _$storeBusinessEmployeeRequestRoleCodeEnum_staff;
    case 'manager':
      return _$storeBusinessEmployeeRequestRoleCodeEnum_manager;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StoreBusinessEmployeeRequestRoleCodeEnum>
    _$storeBusinessEmployeeRequestRoleCodeEnumValues = BuiltSet<
        StoreBusinessEmployeeRequestRoleCodeEnum>(const <StoreBusinessEmployeeRequestRoleCodeEnum>[
  _$storeBusinessEmployeeRequestRoleCodeEnum_staff,
  _$storeBusinessEmployeeRequestRoleCodeEnum_manager,
]);

Serializer<StoreBusinessEmployeeRequestRoleCodeEnum>
    _$storeBusinessEmployeeRequestRoleCodeEnumSerializer =
    _$StoreBusinessEmployeeRequestRoleCodeEnumSerializer();

class _$StoreBusinessEmployeeRequestRoleCodeEnumSerializer
    implements PrimitiveSerializer<StoreBusinessEmployeeRequestRoleCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'staff': 'staff',
    'manager': 'manager',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'staff': 'staff',
    'manager': 'manager',
  };

  @override
  final Iterable<Type> types = const <Type>[
    StoreBusinessEmployeeRequestRoleCodeEnum
  ];
  @override
  final String wireName = 'StoreBusinessEmployeeRequestRoleCodeEnum';

  @override
  Object serialize(Serializers serializers,
          StoreBusinessEmployeeRequestRoleCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StoreBusinessEmployeeRequestRoleCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StoreBusinessEmployeeRequestRoleCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StoreBusinessEmployeeRequest extends StoreBusinessEmployeeRequest {
  @override
  final String displayName;
  @override
  final String username;
  @override
  final String password;
  @override
  final StoreBusinessEmployeeRequestRoleCodeEnum roleCode;

  factory _$StoreBusinessEmployeeRequest(
          [void Function(StoreBusinessEmployeeRequestBuilder)? updates]) =>
      (StoreBusinessEmployeeRequestBuilder()..update(updates))._build();

  _$StoreBusinessEmployeeRequest._(
      {required this.displayName,
      required this.username,
      required this.password,
      required this.roleCode})
      : super._();
  @override
  StoreBusinessEmployeeRequest rebuild(
          void Function(StoreBusinessEmployeeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StoreBusinessEmployeeRequestBuilder toBuilder() =>
      StoreBusinessEmployeeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StoreBusinessEmployeeRequest &&
        displayName == other.displayName &&
        username == other.username &&
        password == other.password &&
        roleCode == other.roleCode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jc(_$hash, roleCode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StoreBusinessEmployeeRequest')
          ..add('displayName', displayName)
          ..add('username', username)
          ..add('password', password)
          ..add('roleCode', roleCode))
        .toString();
  }
}

class StoreBusinessEmployeeRequestBuilder
    implements
        Builder<StoreBusinessEmployeeRequest,
            StoreBusinessEmployeeRequestBuilder> {
  _$StoreBusinessEmployeeRequest? _$v;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _username;
  String? get username => _$this._username;
  set username(String? username) => _$this._username = username;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  StoreBusinessEmployeeRequestRoleCodeEnum? _roleCode;
  StoreBusinessEmployeeRequestRoleCodeEnum? get roleCode => _$this._roleCode;
  set roleCode(StoreBusinessEmployeeRequestRoleCodeEnum? roleCode) =>
      _$this._roleCode = roleCode;

  StoreBusinessEmployeeRequestBuilder() {
    StoreBusinessEmployeeRequest._defaults(this);
  }

  StoreBusinessEmployeeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _displayName = $v.displayName;
      _username = $v.username;
      _password = $v.password;
      _roleCode = $v.roleCode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StoreBusinessEmployeeRequest other) {
    _$v = other as _$StoreBusinessEmployeeRequest;
  }

  @override
  void update(void Function(StoreBusinessEmployeeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StoreBusinessEmployeeRequest build() => _build();

  _$StoreBusinessEmployeeRequest _build() {
    final _$result = _$v ??
        _$StoreBusinessEmployeeRequest._(
          displayName: BuiltValueNullFieldError.checkNotNull(
              displayName, r'StoreBusinessEmployeeRequest', 'displayName'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'StoreBusinessEmployeeRequest', 'username'),
          password: BuiltValueNullFieldError.checkNotNull(
              password, r'StoreBusinessEmployeeRequest', 'password'),
          roleCode: BuiltValueNullFieldError.checkNotNull(
              roleCode, r'StoreBusinessEmployeeRequest', 'roleCode'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

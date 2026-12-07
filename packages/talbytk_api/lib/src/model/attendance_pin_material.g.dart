// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_pin_material.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AttendancePinMaterialIterationsEnum
    _$attendancePinMaterialIterationsEnum_number600000 =
    const AttendancePinMaterialIterationsEnum._('number600000');

AttendancePinMaterialIterationsEnum
    _$attendancePinMaterialIterationsEnumValueOf(String name) {
  switch (name) {
    case 'number600000':
      return _$attendancePinMaterialIterationsEnum_number600000;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendancePinMaterialIterationsEnum>
    _$attendancePinMaterialIterationsEnumValues = BuiltSet<
        AttendancePinMaterialIterationsEnum>(const <AttendancePinMaterialIterationsEnum>[
  _$attendancePinMaterialIterationsEnum_number600000,
]);

const AttendancePinMaterialSchemaEnum
    _$attendancePinMaterialSchemaEnum_number1 =
    const AttendancePinMaterialSchemaEnum._('number1');

AttendancePinMaterialSchemaEnum _$attendancePinMaterialSchemaEnumValueOf(
    String name) {
  switch (name) {
    case 'number1':
      return _$attendancePinMaterialSchemaEnum_number1;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AttendancePinMaterialSchemaEnum>
    _$attendancePinMaterialSchemaEnumValues = BuiltSet<
        AttendancePinMaterialSchemaEnum>(const <AttendancePinMaterialSchemaEnum>[
  _$attendancePinMaterialSchemaEnum_number1,
]);

Serializer<AttendancePinMaterialIterationsEnum>
    _$attendancePinMaterialIterationsEnumSerializer =
    _$AttendancePinMaterialIterationsEnumSerializer();
Serializer<AttendancePinMaterialSchemaEnum>
    _$attendancePinMaterialSchemaEnumSerializer =
    _$AttendancePinMaterialSchemaEnumSerializer();

class _$AttendancePinMaterialIterationsEnumSerializer
    implements PrimitiveSerializer<AttendancePinMaterialIterationsEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number600000': 600000,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    600000: 'number600000',
  };

  @override
  final Iterable<Type> types = const <Type>[
    AttendancePinMaterialIterationsEnum
  ];
  @override
  final String wireName = 'AttendancePinMaterialIterationsEnum';

  @override
  Object serialize(
          Serializers serializers, AttendancePinMaterialIterationsEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendancePinMaterialIterationsEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendancePinMaterialIterationsEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendancePinMaterialSchemaEnumSerializer
    implements PrimitiveSerializer<AttendancePinMaterialSchemaEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1': 1,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1: 'number1',
  };

  @override
  final Iterable<Type> types = const <Type>[AttendancePinMaterialSchemaEnum];
  @override
  final String wireName = 'AttendancePinMaterialSchemaEnum';

  @override
  Object serialize(
          Serializers serializers, AttendancePinMaterialSchemaEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AttendancePinMaterialSchemaEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AttendancePinMaterialSchemaEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AttendancePinMaterial extends AttendancePinMaterial {
  @override
  final AttendancePinMaterialIterationsEnum iterations;
  @override
  final String salt;
  @override
  final String verifier;
  @override
  final AttendancePinMaterialSchemaEnum schema;
  @override
  final String ownerUserId;
  @override
  final String businessId;
  @override
  final String membershipId;
  @override
  final int pinVersion;
  @override
  final int issuedAtMs;
  @override
  final int expiresAtMs;

  factory _$AttendancePinMaterial(
          [void Function(AttendancePinMaterialBuilder)? updates]) =>
      (AttendancePinMaterialBuilder()..update(updates))._build();

  _$AttendancePinMaterial._(
      {required this.iterations,
      required this.salt,
      required this.verifier,
      required this.schema,
      required this.ownerUserId,
      required this.businessId,
      required this.membershipId,
      required this.pinVersion,
      required this.issuedAtMs,
      required this.expiresAtMs})
      : super._();
  @override
  AttendancePinMaterial rebuild(
          void Function(AttendancePinMaterialBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AttendancePinMaterialBuilder toBuilder() =>
      AttendancePinMaterialBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AttendancePinMaterial &&
        iterations == other.iterations &&
        salt == other.salt &&
        verifier == other.verifier &&
        schema == other.schema &&
        ownerUserId == other.ownerUserId &&
        businessId == other.businessId &&
        membershipId == other.membershipId &&
        pinVersion == other.pinVersion &&
        issuedAtMs == other.issuedAtMs &&
        expiresAtMs == other.expiresAtMs;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, iterations.hashCode);
    _$hash = $jc(_$hash, salt.hashCode);
    _$hash = $jc(_$hash, verifier.hashCode);
    _$hash = $jc(_$hash, schema.hashCode);
    _$hash = $jc(_$hash, ownerUserId.hashCode);
    _$hash = $jc(_$hash, businessId.hashCode);
    _$hash = $jc(_$hash, membershipId.hashCode);
    _$hash = $jc(_$hash, pinVersion.hashCode);
    _$hash = $jc(_$hash, issuedAtMs.hashCode);
    _$hash = $jc(_$hash, expiresAtMs.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AttendancePinMaterial')
          ..add('iterations', iterations)
          ..add('salt', salt)
          ..add('verifier', verifier)
          ..add('schema', schema)
          ..add('ownerUserId', ownerUserId)
          ..add('businessId', businessId)
          ..add('membershipId', membershipId)
          ..add('pinVersion', pinVersion)
          ..add('issuedAtMs', issuedAtMs)
          ..add('expiresAtMs', expiresAtMs))
        .toString();
  }
}

class AttendancePinMaterialBuilder
    implements Builder<AttendancePinMaterial, AttendancePinMaterialBuilder> {
  _$AttendancePinMaterial? _$v;

  AttendancePinMaterialIterationsEnum? _iterations;
  AttendancePinMaterialIterationsEnum? get iterations => _$this._iterations;
  set iterations(AttendancePinMaterialIterationsEnum? iterations) =>
      _$this._iterations = iterations;

  String? _salt;
  String? get salt => _$this._salt;
  set salt(String? salt) => _$this._salt = salt;

  String? _verifier;
  String? get verifier => _$this._verifier;
  set verifier(String? verifier) => _$this._verifier = verifier;

  AttendancePinMaterialSchemaEnum? _schema;
  AttendancePinMaterialSchemaEnum? get schema => _$this._schema;
  set schema(AttendancePinMaterialSchemaEnum? schema) =>
      _$this._schema = schema;

  String? _ownerUserId;
  String? get ownerUserId => _$this._ownerUserId;
  set ownerUserId(String? ownerUserId) => _$this._ownerUserId = ownerUserId;

  String? _businessId;
  String? get businessId => _$this._businessId;
  set businessId(String? businessId) => _$this._businessId = businessId;

  String? _membershipId;
  String? get membershipId => _$this._membershipId;
  set membershipId(String? membershipId) => _$this._membershipId = membershipId;

  int? _pinVersion;
  int? get pinVersion => _$this._pinVersion;
  set pinVersion(int? pinVersion) => _$this._pinVersion = pinVersion;

  int? _issuedAtMs;
  int? get issuedAtMs => _$this._issuedAtMs;
  set issuedAtMs(int? issuedAtMs) => _$this._issuedAtMs = issuedAtMs;

  int? _expiresAtMs;
  int? get expiresAtMs => _$this._expiresAtMs;
  set expiresAtMs(int? expiresAtMs) => _$this._expiresAtMs = expiresAtMs;

  AttendancePinMaterialBuilder() {
    AttendancePinMaterial._defaults(this);
  }

  AttendancePinMaterialBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _iterations = $v.iterations;
      _salt = $v.salt;
      _verifier = $v.verifier;
      _schema = $v.schema;
      _ownerUserId = $v.ownerUserId;
      _businessId = $v.businessId;
      _membershipId = $v.membershipId;
      _pinVersion = $v.pinVersion;
      _issuedAtMs = $v.issuedAtMs;
      _expiresAtMs = $v.expiresAtMs;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AttendancePinMaterial other) {
    _$v = other as _$AttendancePinMaterial;
  }

  @override
  void update(void Function(AttendancePinMaterialBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AttendancePinMaterial build() => _build();

  _$AttendancePinMaterial _build() {
    final _$result = _$v ??
        _$AttendancePinMaterial._(
          iterations: BuiltValueNullFieldError.checkNotNull(
              iterations, r'AttendancePinMaterial', 'iterations'),
          salt: BuiltValueNullFieldError.checkNotNull(
              salt, r'AttendancePinMaterial', 'salt'),
          verifier: BuiltValueNullFieldError.checkNotNull(
              verifier, r'AttendancePinMaterial', 'verifier'),
          schema: BuiltValueNullFieldError.checkNotNull(
              schema, r'AttendancePinMaterial', 'schema'),
          ownerUserId: BuiltValueNullFieldError.checkNotNull(
              ownerUserId, r'AttendancePinMaterial', 'ownerUserId'),
          businessId: BuiltValueNullFieldError.checkNotNull(
              businessId, r'AttendancePinMaterial', 'businessId'),
          membershipId: BuiltValueNullFieldError.checkNotNull(
              membershipId, r'AttendancePinMaterial', 'membershipId'),
          pinVersion: BuiltValueNullFieldError.checkNotNull(
              pinVersion, r'AttendancePinMaterial', 'pinVersion'),
          issuedAtMs: BuiltValueNullFieldError.checkNotNull(
              issuedAtMs, r'AttendancePinMaterial', 'issuedAtMs'),
          expiresAtMs: BuiltValueNullFieldError.checkNotNull(
              expiresAtMs, r'AttendancePinMaterial', 'expiresAtMs'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

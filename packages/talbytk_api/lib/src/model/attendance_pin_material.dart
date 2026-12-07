//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'attendance_pin_material.g.dart';

/// AttendancePinMaterial
///
/// Properties:
/// * [iterations] 
/// * [salt] - Base64 encoded 32-byte salt.
/// * [verifier] - Sensitive base64 encoded local verifier. Store securely; never log.
/// * [schema] 
/// * [ownerUserId] 
/// * [businessId] 
/// * [membershipId] 
/// * [pinVersion] 
/// * [issuedAtMs] 
/// * [expiresAtMs] 
@BuiltValue()
abstract class AttendancePinMaterial implements Built<AttendancePinMaterial, AttendancePinMaterialBuilder> {
  @BuiltValueField(wireName: r'iterations')
  AttendancePinMaterialIterationsEnum get iterations;
  // enum iterationsEnum {  600000,  };

  /// Base64 encoded 32-byte salt.
  @BuiltValueField(wireName: r'salt')
  String get salt;

  /// Sensitive base64 encoded local verifier. Store securely; never log.
  @BuiltValueField(wireName: r'verifier')
  String get verifier;

  @BuiltValueField(wireName: r'schema')
  AttendancePinMaterialSchemaEnum get schema;
  // enum schemaEnum {  1,  };

  @BuiltValueField(wireName: r'owner_user_id')
  String get ownerUserId;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'membership_id')
  String get membershipId;

  @BuiltValueField(wireName: r'pin_version')
  int get pinVersion;

  @BuiltValueField(wireName: r'issued_at_ms')
  int get issuedAtMs;

  @BuiltValueField(wireName: r'expires_at_ms')
  int get expiresAtMs;

  AttendancePinMaterial._();

  factory AttendancePinMaterial([void updates(AttendancePinMaterialBuilder b)]) = _$AttendancePinMaterial;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AttendancePinMaterialBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AttendancePinMaterial> get serializer => _$AttendancePinMaterialSerializer();
}

class _$AttendancePinMaterialSerializer implements PrimitiveSerializer<AttendancePinMaterial> {
  @override
  final Iterable<Type> types = const [AttendancePinMaterial, _$AttendancePinMaterial];

  @override
  final String wireName = r'AttendancePinMaterial';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AttendancePinMaterial object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'iterations';
    yield serializers.serialize(
      object.iterations,
      specifiedType: const FullType(AttendancePinMaterialIterationsEnum),
    );
    yield r'salt';
    yield serializers.serialize(
      object.salt,
      specifiedType: const FullType(String),
    );
    yield r'verifier';
    yield serializers.serialize(
      object.verifier,
      specifiedType: const FullType(String),
    );
    yield r'schema';
    yield serializers.serialize(
      object.schema,
      specifiedType: const FullType(AttendancePinMaterialSchemaEnum),
    );
    yield r'owner_user_id';
    yield serializers.serialize(
      object.ownerUserId,
      specifiedType: const FullType(String),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'membership_id';
    yield serializers.serialize(
      object.membershipId,
      specifiedType: const FullType(String),
    );
    yield r'pin_version';
    yield serializers.serialize(
      object.pinVersion,
      specifiedType: const FullType(int),
    );
    yield r'issued_at_ms';
    yield serializers.serialize(
      object.issuedAtMs,
      specifiedType: const FullType(int),
    );
    yield r'expires_at_ms';
    yield serializers.serialize(
      object.expiresAtMs,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AttendancePinMaterial object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AttendancePinMaterialBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'iterations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendancePinMaterialIterationsEnum),
          ) as AttendancePinMaterialIterationsEnum;
          result.iterations = valueDes;
          break;
        case r'salt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.salt = valueDes;
          break;
        case r'verifier':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.verifier = valueDes;
          break;
        case r'schema':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AttendancePinMaterialSchemaEnum),
          ) as AttendancePinMaterialSchemaEnum;
          result.schema = valueDes;
          break;
        case r'owner_user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.ownerUserId = valueDes;
          break;
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'membership_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.membershipId = valueDes;
          break;
        case r'pin_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pinVersion = valueDes;
          break;
        case r'issued_at_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.issuedAtMs = valueDes;
          break;
        case r'expires_at_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresAtMs = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AttendancePinMaterial deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AttendancePinMaterialBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

class AttendancePinMaterialIterationsEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 600000)
  static const AttendancePinMaterialIterationsEnum number600000 = _$attendancePinMaterialIterationsEnum_number600000;

  static Serializer<AttendancePinMaterialIterationsEnum> get serializer => _$attendancePinMaterialIterationsEnumSerializer;

  const AttendancePinMaterialIterationsEnum._(String name): super(name);

  static BuiltSet<AttendancePinMaterialIterationsEnum> get values => _$attendancePinMaterialIterationsEnumValues;
  static AttendancePinMaterialIterationsEnum valueOf(String name) => _$attendancePinMaterialIterationsEnumValueOf(name);
}

class AttendancePinMaterialSchemaEnum extends EnumClass {

  @BuiltValueEnumConst(wireNumber: 1)
  static const AttendancePinMaterialSchemaEnum number1 = _$attendancePinMaterialSchemaEnum_number1;

  static Serializer<AttendancePinMaterialSchemaEnum> get serializer => _$attendancePinMaterialSchemaEnumSerializer;

  const AttendancePinMaterialSchemaEnum._(String name): super(name);

  static BuiltSet<AttendancePinMaterialSchemaEnum> get values => _$attendancePinMaterialSchemaEnumValues;
  static AttendancePinMaterialSchemaEnum valueOf(String name) => _$attendancePinMaterialSchemaEnumValueOf(name);
}


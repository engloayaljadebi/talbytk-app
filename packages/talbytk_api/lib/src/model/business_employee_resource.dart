//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'business_employee_resource.g.dart';

/// BusinessEmployeeResource
///
/// Properties:
/// * [businessMembershipId] 
/// * [userId] 
/// * [businessId] 
/// * [username] 
/// * [displayName] 
/// * [status] 
/// * [roleCode] 
/// * [joinedAt] 
@BuiltValue()
abstract class BusinessEmployeeResource implements Built<BusinessEmployeeResource, BusinessEmployeeResourceBuilder> {
  @BuiltValueField(wireName: r'business_membership_id')
  String get businessMembershipId;

  @BuiltValueField(wireName: r'user_id')
  String get userId;

  @BuiltValueField(wireName: r'business_id')
  String get businessId;

  @BuiltValueField(wireName: r'username')
  String get username;

  @BuiltValueField(wireName: r'display_name')
  String get displayName;

  @BuiltValueField(wireName: r'status')
  String get status;

  @BuiltValueField(wireName: r'role_code')
  String get roleCode;

  @BuiltValueField(wireName: r'joined_at')
  String? get joinedAt;

  BusinessEmployeeResource._();

  factory BusinessEmployeeResource([void updates(BusinessEmployeeResourceBuilder b)]) = _$BusinessEmployeeResource;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BusinessEmployeeResourceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BusinessEmployeeResource> get serializer => _$BusinessEmployeeResourceSerializer();
}

class _$BusinessEmployeeResourceSerializer implements PrimitiveSerializer<BusinessEmployeeResource> {
  @override
  final Iterable<Type> types = const [BusinessEmployeeResource, _$BusinessEmployeeResource];

  @override
  final String wireName = r'BusinessEmployeeResource';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BusinessEmployeeResource object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'business_membership_id';
    yield serializers.serialize(
      object.businessMembershipId,
      specifiedType: const FullType(String),
    );
    yield r'user_id';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
    yield r'business_id';
    yield serializers.serialize(
      object.businessId,
      specifiedType: const FullType(String),
    );
    yield r'username';
    yield serializers.serialize(
      object.username,
      specifiedType: const FullType(String),
    );
    yield r'display_name';
    yield serializers.serialize(
      object.displayName,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(String),
    );
    yield r'role_code';
    yield serializers.serialize(
      object.roleCode,
      specifiedType: const FullType(String),
    );
    yield r'joined_at';
    yield object.joinedAt == null ? null : serializers.serialize(
      object.joinedAt,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BusinessEmployeeResource object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BusinessEmployeeResourceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'business_membership_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessMembershipId = valueDes;
          break;
        case r'user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        case r'business_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.businessId = valueDes;
          break;
        case r'username':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.username = valueDes;
          break;
        case r'display_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.displayName = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.status = valueDes;
          break;
        case r'role_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.roleCode = valueDes;
          break;
        case r'joined_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.joinedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BusinessEmployeeResource deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BusinessEmployeeResourceBuilder();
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


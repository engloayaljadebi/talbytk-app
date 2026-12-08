//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'store_business_employee_request.g.dart';

/// StoreBusinessEmployeeRequest
///
/// Properties:
/// * [displayName] 
/// * [username] 
/// * [password] 
/// * [roleCode] 
@BuiltValue()
abstract class StoreBusinessEmployeeRequest implements Built<StoreBusinessEmployeeRequest, StoreBusinessEmployeeRequestBuilder> {
  @BuiltValueField(wireName: r'display_name')
  String get displayName;

  @BuiltValueField(wireName: r'username')
  String get username;

  @BuiltValueField(wireName: r'password')
  String get password;

  @BuiltValueField(wireName: r'role_code')
  StoreBusinessEmployeeRequestRoleCodeEnum get roleCode;
  // enum roleCodeEnum {  staff,  manager,  };

  StoreBusinessEmployeeRequest._();

  factory StoreBusinessEmployeeRequest([void updates(StoreBusinessEmployeeRequestBuilder b)]) = _$StoreBusinessEmployeeRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StoreBusinessEmployeeRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StoreBusinessEmployeeRequest> get serializer => _$StoreBusinessEmployeeRequestSerializer();
}

class _$StoreBusinessEmployeeRequestSerializer implements PrimitiveSerializer<StoreBusinessEmployeeRequest> {
  @override
  final Iterable<Type> types = const [StoreBusinessEmployeeRequest, _$StoreBusinessEmployeeRequest];

  @override
  final String wireName = r'StoreBusinessEmployeeRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StoreBusinessEmployeeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'display_name';
    yield serializers.serialize(
      object.displayName,
      specifiedType: const FullType(String),
    );
    yield r'username';
    yield serializers.serialize(
      object.username,
      specifiedType: const FullType(String),
    );
    yield r'password';
    yield serializers.serialize(
      object.password,
      specifiedType: const FullType(String),
    );
    yield r'role_code';
    yield serializers.serialize(
      object.roleCode,
      specifiedType: const FullType(StoreBusinessEmployeeRequestRoleCodeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StoreBusinessEmployeeRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StoreBusinessEmployeeRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'display_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.displayName = valueDes;
          break;
        case r'username':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.username = valueDes;
          break;
        case r'password':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.password = valueDes;
          break;
        case r'role_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(StoreBusinessEmployeeRequestRoleCodeEnum),
          ) as StoreBusinessEmployeeRequestRoleCodeEnum;
          result.roleCode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StoreBusinessEmployeeRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StoreBusinessEmployeeRequestBuilder();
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

class StoreBusinessEmployeeRequestRoleCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'staff')
  static const StoreBusinessEmployeeRequestRoleCodeEnum staff = _$storeBusinessEmployeeRequestRoleCodeEnum_staff;
  @BuiltValueEnumConst(wireName: r'manager')
  static const StoreBusinessEmployeeRequestRoleCodeEnum manager = _$storeBusinessEmployeeRequestRoleCodeEnum_manager;

  static Serializer<StoreBusinessEmployeeRequestRoleCodeEnum> get serializer => _$storeBusinessEmployeeRequestRoleCodeEnumSerializer;

  const StoreBusinessEmployeeRequestRoleCodeEnum._(String name): super(name);

  static BuiltSet<StoreBusinessEmployeeRequestRoleCodeEnum> get values => _$storeBusinessEmployeeRequestRoleCodeEnumValues;
  static StoreBusinessEmployeeRequestRoleCodeEnum valueOf(String name) => _$storeBusinessEmployeeRequestRoleCodeEnumValueOf(name);
}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/business_employee_resource.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'business_employee_store201_response.g.dart';

/// BusinessEmployeeStore201Response
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class BusinessEmployeeStore201Response implements Built<BusinessEmployeeStore201Response, BusinessEmployeeStore201ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  BusinessEmployeeResource get data;

  BusinessEmployeeStore201Response._();

  factory BusinessEmployeeStore201Response([void updates(BusinessEmployeeStore201ResponseBuilder b)]) = _$BusinessEmployeeStore201Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BusinessEmployeeStore201ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BusinessEmployeeStore201Response> get serializer => _$BusinessEmployeeStore201ResponseSerializer();
}

class _$BusinessEmployeeStore201ResponseSerializer implements PrimitiveSerializer<BusinessEmployeeStore201Response> {
  @override
  final Iterable<Type> types = const [BusinessEmployeeStore201Response, _$BusinessEmployeeStore201Response];

  @override
  final String wireName = r'BusinessEmployeeStore201Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BusinessEmployeeStore201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(BusinessEmployeeResource),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BusinessEmployeeStore201Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BusinessEmployeeStore201ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BusinessEmployeeResource),
          ) as BusinessEmployeeResource;
          result.data.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BusinessEmployeeStore201Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BusinessEmployeeStore201ResponseBuilder();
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


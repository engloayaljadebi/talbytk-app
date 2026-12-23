//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_schema_categories200_response_any_of1.g.dart';

/// CatalogSchemaCategories200ResponseAnyOf1
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class CatalogSchemaCategories200ResponseAnyOf1 implements Built<CatalogSchemaCategories200ResponseAnyOf1, CatalogSchemaCategories200ResponseAnyOf1Builder> {
  @BuiltValueField(wireName: r'data')
  BuiltList<String> get data;

  CatalogSchemaCategories200ResponseAnyOf1._();

  factory CatalogSchemaCategories200ResponseAnyOf1([void updates(CatalogSchemaCategories200ResponseAnyOf1Builder b)]) = _$CatalogSchemaCategories200ResponseAnyOf1;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogSchemaCategories200ResponseAnyOf1Builder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogSchemaCategories200ResponseAnyOf1> get serializer => _$CatalogSchemaCategories200ResponseAnyOf1Serializer();
}

class _$CatalogSchemaCategories200ResponseAnyOf1Serializer implements PrimitiveSerializer<CatalogSchemaCategories200ResponseAnyOf1> {
  @override
  final Iterable<Type> types = const [CatalogSchemaCategories200ResponseAnyOf1, _$CatalogSchemaCategories200ResponseAnyOf1];

  @override
  final String wireName = r'CatalogSchemaCategories200ResponseAnyOf1';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogSchemaCategories200ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogSchemaCategories200ResponseAnyOf1 object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogSchemaCategories200ResponseAnyOf1Builder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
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
  CatalogSchemaCategories200ResponseAnyOf1 deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogSchemaCategories200ResponseAnyOf1Builder();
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


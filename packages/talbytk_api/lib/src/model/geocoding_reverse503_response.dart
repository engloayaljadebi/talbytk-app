//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'geocoding_reverse503_response.g.dart';

/// GeocodingReverse503Response
///
/// Properties:
/// * [message] 
/// * [code] 
@BuiltValue()
abstract class GeocodingReverse503Response implements Built<GeocodingReverse503Response, GeocodingReverse503ResponseBuilder> {
  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'code')
  GeocodingReverse503ResponseCodeEnum get code;
  // enum codeEnum {  GEOCODING_UNAVAILABLE,  };

  GeocodingReverse503Response._();

  factory GeocodingReverse503Response([void updates(GeocodingReverse503ResponseBuilder b)]) = _$GeocodingReverse503Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GeocodingReverse503ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GeocodingReverse503Response> get serializer => _$GeocodingReverse503ResponseSerializer();
}

class _$GeocodingReverse503ResponseSerializer implements PrimitiveSerializer<GeocodingReverse503Response> {
  @override
  final Iterable<Type> types = const [GeocodingReverse503Response, _$GeocodingReverse503Response];

  @override
  final String wireName = r'GeocodingReverse503Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GeocodingReverse503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(GeocodingReverse503ResponseCodeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GeocodingReverse503Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GeocodingReverse503ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(GeocodingReverse503ResponseCodeEnum),
          ) as GeocodingReverse503ResponseCodeEnum;
          result.code = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GeocodingReverse503Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GeocodingReverse503ResponseBuilder();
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

class GeocodingReverse503ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'GEOCODING_UNAVAILABLE')
  static const GeocodingReverse503ResponseCodeEnum GEOCODING_UNAVAILABLE = _$geocodingReverse503ResponseCodeEnum_GEOCODING_UNAVAILABLE;

  static Serializer<GeocodingReverse503ResponseCodeEnum> get serializer => _$geocodingReverse503ResponseCodeEnumSerializer;

  const GeocodingReverse503ResponseCodeEnum._(String name): super(name);

  static BuiltSet<GeocodingReverse503ResponseCodeEnum> get values => _$geocodingReverse503ResponseCodeEnumValues;
  static GeocodingReverse503ResponseCodeEnum valueOf(String name) => _$geocodingReverse503ResponseCodeEnumValueOf(name);
}


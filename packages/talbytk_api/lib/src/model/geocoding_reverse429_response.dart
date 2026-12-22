//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'geocoding_reverse429_response.g.dart';

/// GeocodingReverse429Response
///
/// Properties:
/// * [message] 
/// * [code] 
@BuiltValue()
abstract class GeocodingReverse429Response implements Built<GeocodingReverse429Response, GeocodingReverse429ResponseBuilder> {
  @BuiltValueField(wireName: r'message')
  String get message;

  @BuiltValueField(wireName: r'code')
  GeocodingReverse429ResponseCodeEnum get code;
  // enum codeEnum {  GEOCODING_BUSY,  };

  GeocodingReverse429Response._();

  factory GeocodingReverse429Response([void updates(GeocodingReverse429ResponseBuilder b)]) = _$GeocodingReverse429Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GeocodingReverse429ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GeocodingReverse429Response> get serializer => _$GeocodingReverse429ResponseSerializer();
}

class _$GeocodingReverse429ResponseSerializer implements PrimitiveSerializer<GeocodingReverse429Response> {
  @override
  final Iterable<Type> types = const [GeocodingReverse429Response, _$GeocodingReverse429Response];

  @override
  final String wireName = r'GeocodingReverse429Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GeocodingReverse429Response object, {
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
      specifiedType: const FullType(GeocodingReverse429ResponseCodeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GeocodingReverse429Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GeocodingReverse429ResponseBuilder result,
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
            specifiedType: const FullType(GeocodingReverse429ResponseCodeEnum),
          ) as GeocodingReverse429ResponseCodeEnum;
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
  GeocodingReverse429Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GeocodingReverse429ResponseBuilder();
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

class GeocodingReverse429ResponseCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'GEOCODING_BUSY')
  static const GeocodingReverse429ResponseCodeEnum GEOCODING_BUSY = _$geocodingReverse429ResponseCodeEnum_GEOCODING_BUSY;

  static Serializer<GeocodingReverse429ResponseCodeEnum> get serializer => _$geocodingReverse429ResponseCodeEnumSerializer;

  const GeocodingReverse429ResponseCodeEnum._(String name): super(name);

  static BuiltSet<GeocodingReverse429ResponseCodeEnum> get values => _$geocodingReverse429ResponseCodeEnumValues;
  static GeocodingReverse429ResponseCodeEnum valueOf(String name) => _$geocodingReverse429ResponseCodeEnumValueOf(name);
}


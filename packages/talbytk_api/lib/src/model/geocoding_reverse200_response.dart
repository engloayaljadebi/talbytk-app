//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:talbytk_api/src/model/geocoding_reverse200_response_data.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'geocoding_reverse200_response.g.dart';

/// GeocodingReverse200Response
///
/// Properties:
/// * [data] 
@BuiltValue()
abstract class GeocodingReverse200Response implements Built<GeocodingReverse200Response, GeocodingReverse200ResponseBuilder> {
  @BuiltValueField(wireName: r'data')
  GeocodingReverse200ResponseData get data;

  GeocodingReverse200Response._();

  factory GeocodingReverse200Response([void updates(GeocodingReverse200ResponseBuilder b)]) = _$GeocodingReverse200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GeocodingReverse200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GeocodingReverse200Response> get serializer => _$GeocodingReverse200ResponseSerializer();
}

class _$GeocodingReverse200ResponseSerializer implements PrimitiveSerializer<GeocodingReverse200Response> {
  @override
  final Iterable<Type> types = const [GeocodingReverse200Response, _$GeocodingReverse200Response];

  @override
  final String wireName = r'GeocodingReverse200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GeocodingReverse200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(GeocodingReverse200ResponseData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GeocodingReverse200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GeocodingReverse200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(GeocodingReverse200ResponseData),
          ) as GeocodingReverse200ResponseData;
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
  GeocodingReverse200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GeocodingReverse200ResponseBuilder();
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


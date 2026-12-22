//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'geocoding_reverse200_response_data.g.dart';

/// GeocodingReverse200ResponseData
///
/// Properties:
/// * [countryCode] 
/// * [administrativeArea] 
/// * [locality] 
/// * [district] 
/// * [streetAddress] 
@BuiltValue()
abstract class GeocodingReverse200ResponseData implements Built<GeocodingReverse200ResponseData, GeocodingReverse200ResponseDataBuilder> {
  @BuiltValueField(wireName: r'country_code')
  String? get countryCode;

  @BuiltValueField(wireName: r'administrative_area')
  String? get administrativeArea;

  @BuiltValueField(wireName: r'locality')
  String? get locality;

  @BuiltValueField(wireName: r'district')
  String? get district;

  @BuiltValueField(wireName: r'street_address')
  String? get streetAddress;

  GeocodingReverse200ResponseData._();

  factory GeocodingReverse200ResponseData([void updates(GeocodingReverse200ResponseDataBuilder b)]) = _$GeocodingReverse200ResponseData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GeocodingReverse200ResponseDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GeocodingReverse200ResponseData> get serializer => _$GeocodingReverse200ResponseDataSerializer();
}

class _$GeocodingReverse200ResponseDataSerializer implements PrimitiveSerializer<GeocodingReverse200ResponseData> {
  @override
  final Iterable<Type> types = const [GeocodingReverse200ResponseData, _$GeocodingReverse200ResponseData];

  @override
  final String wireName = r'GeocodingReverse200ResponseData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GeocodingReverse200ResponseData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'country_code';
    yield object.countryCode == null ? null : serializers.serialize(
      object.countryCode,
      specifiedType: const FullType.nullable(String),
    );
    yield r'administrative_area';
    yield object.administrativeArea == null ? null : serializers.serialize(
      object.administrativeArea,
      specifiedType: const FullType.nullable(String),
    );
    yield r'locality';
    yield object.locality == null ? null : serializers.serialize(
      object.locality,
      specifiedType: const FullType.nullable(String),
    );
    yield r'district';
    yield object.district == null ? null : serializers.serialize(
      object.district,
      specifiedType: const FullType.nullable(String),
    );
    yield r'street_address';
    yield object.streetAddress == null ? null : serializers.serialize(
      object.streetAddress,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GeocodingReverse200ResponseData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GeocodingReverse200ResponseDataBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'country_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.countryCode = valueDes;
          break;
        case r'administrative_area':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.administrativeArea = valueDes;
          break;
        case r'locality':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.locality = valueDes;
          break;
        case r'district':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.district = valueDes;
          break;
        case r'street_address':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.streetAddress = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GeocodingReverse200ResponseData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GeocodingReverse200ResponseDataBuilder();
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


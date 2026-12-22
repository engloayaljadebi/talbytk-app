// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geocoding_reverse503_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GeocodingReverse503ResponseCodeEnum
    _$geocodingReverse503ResponseCodeEnum_GEOCODING_UNAVAILABLE =
    const GeocodingReverse503ResponseCodeEnum._('GEOCODING_UNAVAILABLE');

GeocodingReverse503ResponseCodeEnum
    _$geocodingReverse503ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'GEOCODING_UNAVAILABLE':
      return _$geocodingReverse503ResponseCodeEnum_GEOCODING_UNAVAILABLE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GeocodingReverse503ResponseCodeEnum>
    _$geocodingReverse503ResponseCodeEnumValues = BuiltSet<
        GeocodingReverse503ResponseCodeEnum>(const <GeocodingReverse503ResponseCodeEnum>[
  _$geocodingReverse503ResponseCodeEnum_GEOCODING_UNAVAILABLE,
]);

Serializer<GeocodingReverse503ResponseCodeEnum>
    _$geocodingReverse503ResponseCodeEnumSerializer =
    _$GeocodingReverse503ResponseCodeEnumSerializer();

class _$GeocodingReverse503ResponseCodeEnumSerializer
    implements PrimitiveSerializer<GeocodingReverse503ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'GEOCODING_UNAVAILABLE': 'GEOCODING_UNAVAILABLE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'GEOCODING_UNAVAILABLE': 'GEOCODING_UNAVAILABLE',
  };

  @override
  final Iterable<Type> types = const <Type>[
    GeocodingReverse503ResponseCodeEnum
  ];
  @override
  final String wireName = 'GeocodingReverse503ResponseCodeEnum';

  @override
  Object serialize(
          Serializers serializers, GeocodingReverse503ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GeocodingReverse503ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GeocodingReverse503ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GeocodingReverse503Response extends GeocodingReverse503Response {
  @override
  final String message;
  @override
  final GeocodingReverse503ResponseCodeEnum code;

  factory _$GeocodingReverse503Response(
          [void Function(GeocodingReverse503ResponseBuilder)? updates]) =>
      (GeocodingReverse503ResponseBuilder()..update(updates))._build();

  _$GeocodingReverse503Response._({required this.message, required this.code})
      : super._();
  @override
  GeocodingReverse503Response rebuild(
          void Function(GeocodingReverse503ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GeocodingReverse503ResponseBuilder toBuilder() =>
      GeocodingReverse503ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GeocodingReverse503Response &&
        message == other.message &&
        code == other.code;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GeocodingReverse503Response')
          ..add('message', message)
          ..add('code', code))
        .toString();
  }
}

class GeocodingReverse503ResponseBuilder
    implements
        Builder<GeocodingReverse503Response,
            GeocodingReverse503ResponseBuilder> {
  _$GeocodingReverse503Response? _$v;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  GeocodingReverse503ResponseCodeEnum? _code;
  GeocodingReverse503ResponseCodeEnum? get code => _$this._code;
  set code(GeocodingReverse503ResponseCodeEnum? code) => _$this._code = code;

  GeocodingReverse503ResponseBuilder() {
    GeocodingReverse503Response._defaults(this);
  }

  GeocodingReverse503ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _code = $v.code;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GeocodingReverse503Response other) {
    _$v = other as _$GeocodingReverse503Response;
  }

  @override
  void update(void Function(GeocodingReverse503ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GeocodingReverse503Response build() => _build();

  _$GeocodingReverse503Response _build() {
    final _$result = _$v ??
        _$GeocodingReverse503Response._(
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'GeocodingReverse503Response', 'message'),
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'GeocodingReverse503Response', 'code'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

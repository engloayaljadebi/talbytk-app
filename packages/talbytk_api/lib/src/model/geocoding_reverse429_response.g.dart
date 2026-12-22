// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geocoding_reverse429_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GeocodingReverse429ResponseCodeEnum
    _$geocodingReverse429ResponseCodeEnum_GEOCODING_BUSY =
    const GeocodingReverse429ResponseCodeEnum._('GEOCODING_BUSY');

GeocodingReverse429ResponseCodeEnum
    _$geocodingReverse429ResponseCodeEnumValueOf(String name) {
  switch (name) {
    case 'GEOCODING_BUSY':
      return _$geocodingReverse429ResponseCodeEnum_GEOCODING_BUSY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GeocodingReverse429ResponseCodeEnum>
    _$geocodingReverse429ResponseCodeEnumValues = BuiltSet<
        GeocodingReverse429ResponseCodeEnum>(const <GeocodingReverse429ResponseCodeEnum>[
  _$geocodingReverse429ResponseCodeEnum_GEOCODING_BUSY,
]);

Serializer<GeocodingReverse429ResponseCodeEnum>
    _$geocodingReverse429ResponseCodeEnumSerializer =
    _$GeocodingReverse429ResponseCodeEnumSerializer();

class _$GeocodingReverse429ResponseCodeEnumSerializer
    implements PrimitiveSerializer<GeocodingReverse429ResponseCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'GEOCODING_BUSY': 'GEOCODING_BUSY',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'GEOCODING_BUSY': 'GEOCODING_BUSY',
  };

  @override
  final Iterable<Type> types = const <Type>[
    GeocodingReverse429ResponseCodeEnum
  ];
  @override
  final String wireName = 'GeocodingReverse429ResponseCodeEnum';

  @override
  Object serialize(
          Serializers serializers, GeocodingReverse429ResponseCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GeocodingReverse429ResponseCodeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GeocodingReverse429ResponseCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GeocodingReverse429Response extends GeocodingReverse429Response {
  @override
  final String message;
  @override
  final GeocodingReverse429ResponseCodeEnum code;

  factory _$GeocodingReverse429Response(
          [void Function(GeocodingReverse429ResponseBuilder)? updates]) =>
      (GeocodingReverse429ResponseBuilder()..update(updates))._build();

  _$GeocodingReverse429Response._({required this.message, required this.code})
      : super._();
  @override
  GeocodingReverse429Response rebuild(
          void Function(GeocodingReverse429ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GeocodingReverse429ResponseBuilder toBuilder() =>
      GeocodingReverse429ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GeocodingReverse429Response &&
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
    return (newBuiltValueToStringHelper(r'GeocodingReverse429Response')
          ..add('message', message)
          ..add('code', code))
        .toString();
  }
}

class GeocodingReverse429ResponseBuilder
    implements
        Builder<GeocodingReverse429Response,
            GeocodingReverse429ResponseBuilder> {
  _$GeocodingReverse429Response? _$v;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  GeocodingReverse429ResponseCodeEnum? _code;
  GeocodingReverse429ResponseCodeEnum? get code => _$this._code;
  set code(GeocodingReverse429ResponseCodeEnum? code) => _$this._code = code;

  GeocodingReverse429ResponseBuilder() {
    GeocodingReverse429Response._defaults(this);
  }

  GeocodingReverse429ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _message = $v.message;
      _code = $v.code;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GeocodingReverse429Response other) {
    _$v = other as _$GeocodingReverse429Response;
  }

  @override
  void update(void Function(GeocodingReverse429ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GeocodingReverse429Response build() => _build();

  _$GeocodingReverse429Response _build() {
    final _$result = _$v ??
        _$GeocodingReverse429Response._(
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'GeocodingReverse429Response', 'message'),
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'GeocodingReverse429Response', 'code'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

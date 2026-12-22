// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geocoding_reverse200_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GeocodingReverse200Response extends GeocodingReverse200Response {
  @override
  final GeocodingReverse200ResponseData data;

  factory _$GeocodingReverse200Response(
          [void Function(GeocodingReverse200ResponseBuilder)? updates]) =>
      (GeocodingReverse200ResponseBuilder()..update(updates))._build();

  _$GeocodingReverse200Response._({required this.data}) : super._();
  @override
  GeocodingReverse200Response rebuild(
          void Function(GeocodingReverse200ResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GeocodingReverse200ResponseBuilder toBuilder() =>
      GeocodingReverse200ResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GeocodingReverse200Response && data == other.data;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GeocodingReverse200Response')
          ..add('data', data))
        .toString();
  }
}

class GeocodingReverse200ResponseBuilder
    implements
        Builder<GeocodingReverse200Response,
            GeocodingReverse200ResponseBuilder> {
  _$GeocodingReverse200Response? _$v;

  GeocodingReverse200ResponseDataBuilder? _data;
  GeocodingReverse200ResponseDataBuilder get data =>
      _$this._data ??= GeocodingReverse200ResponseDataBuilder();
  set data(GeocodingReverse200ResponseDataBuilder? data) => _$this._data = data;

  GeocodingReverse200ResponseBuilder() {
    GeocodingReverse200Response._defaults(this);
  }

  GeocodingReverse200ResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GeocodingReverse200Response other) {
    _$v = other as _$GeocodingReverse200Response;
  }

  @override
  void update(void Function(GeocodingReverse200ResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GeocodingReverse200Response build() => _build();

  _$GeocodingReverse200Response _build() {
    _$GeocodingReverse200Response _$result;
    try {
      _$result = _$v ??
          _$GeocodingReverse200Response._(
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'GeocodingReverse200Response', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

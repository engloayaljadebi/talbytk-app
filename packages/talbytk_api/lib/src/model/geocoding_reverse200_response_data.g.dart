// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geocoding_reverse200_response_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GeocodingReverse200ResponseData
    extends GeocodingReverse200ResponseData {
  @override
  final String? countryCode;
  @override
  final String? administrativeArea;
  @override
  final String? locality;
  @override
  final String? district;
  @override
  final String? streetAddress;

  factory _$GeocodingReverse200ResponseData(
          [void Function(GeocodingReverse200ResponseDataBuilder)? updates]) =>
      (GeocodingReverse200ResponseDataBuilder()..update(updates))._build();

  _$GeocodingReverse200ResponseData._(
      {this.countryCode,
      this.administrativeArea,
      this.locality,
      this.district,
      this.streetAddress})
      : super._();
  @override
  GeocodingReverse200ResponseData rebuild(
          void Function(GeocodingReverse200ResponseDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GeocodingReverse200ResponseDataBuilder toBuilder() =>
      GeocodingReverse200ResponseDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GeocodingReverse200ResponseData &&
        countryCode == other.countryCode &&
        administrativeArea == other.administrativeArea &&
        locality == other.locality &&
        district == other.district &&
        streetAddress == other.streetAddress;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, countryCode.hashCode);
    _$hash = $jc(_$hash, administrativeArea.hashCode);
    _$hash = $jc(_$hash, locality.hashCode);
    _$hash = $jc(_$hash, district.hashCode);
    _$hash = $jc(_$hash, streetAddress.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GeocodingReverse200ResponseData')
          ..add('countryCode', countryCode)
          ..add('administrativeArea', administrativeArea)
          ..add('locality', locality)
          ..add('district', district)
          ..add('streetAddress', streetAddress))
        .toString();
  }
}

class GeocodingReverse200ResponseDataBuilder
    implements
        Builder<GeocodingReverse200ResponseData,
            GeocodingReverse200ResponseDataBuilder> {
  _$GeocodingReverse200ResponseData? _$v;

  String? _countryCode;
  String? get countryCode => _$this._countryCode;
  set countryCode(String? countryCode) => _$this._countryCode = countryCode;

  String? _administrativeArea;
  String? get administrativeArea => _$this._administrativeArea;
  set administrativeArea(String? administrativeArea) =>
      _$this._administrativeArea = administrativeArea;

  String? _locality;
  String? get locality => _$this._locality;
  set locality(String? locality) => _$this._locality = locality;

  String? _district;
  String? get district => _$this._district;
  set district(String? district) => _$this._district = district;

  String? _streetAddress;
  String? get streetAddress => _$this._streetAddress;
  set streetAddress(String? streetAddress) =>
      _$this._streetAddress = streetAddress;

  GeocodingReverse200ResponseDataBuilder() {
    GeocodingReverse200ResponseData._defaults(this);
  }

  GeocodingReverse200ResponseDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _countryCode = $v.countryCode;
      _administrativeArea = $v.administrativeArea;
      _locality = $v.locality;
      _district = $v.district;
      _streetAddress = $v.streetAddress;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GeocodingReverse200ResponseData other) {
    _$v = other as _$GeocodingReverse200ResponseData;
  }

  @override
  void update(void Function(GeocodingReverse200ResponseDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GeocodingReverse200ResponseData build() => _build();

  _$GeocodingReverse200ResponseData _build() {
    final _$result = _$v ??
        _$GeocodingReverse200ResponseData._(
          countryCode: countryCode,
          administrativeArea: administrativeArea,
          locality: locality,
          district: district,
          streetAddress: streetAddress,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

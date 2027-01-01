import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk_api/talbytk_api.dart';

import '../../../domain/entities/business_location_entity.dart';

abstract interface class BusinessLocationRemoteDataSource {
  Future<List<BusinessLocationEntity>> fetchLocations(String businessId);

  Future<BusinessLocationEntity> updateLocation({
    required String businessId,
    required String locationId,
    required SaveBusinessLocationInput input,
  });

  Future<BusinessLocationEntity> createPrimaryLocation({
    required String businessId,
    required SaveBusinessLocationInput input,
  });
}

final class BusinessLocationRemoteDataSourceImpl
    implements BusinessLocationRemoteDataSource {
  const BusinessLocationRemoteDataSourceImpl(this._apiClient);

  final GeneratedApiClient _apiClient;

  @override
  Future<List<BusinessLocationEntity>> fetchLocations(String businessId) async {
    final authExtra = _apiClient.captureProtectedRequestAuthExtra();
    final response = await _apiClient.businessLocations.businessLocationIndex(
      business: businessId,
      extra: authExtra,
    );
    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);
    final items = response.data?.data;
    if (items == null) {
      return const [];
    }
    return items.map(_mapResource).toList(growable: false);
  }

  @override
  Future<BusinessLocationEntity> updateLocation({
    required String businessId,
    required String locationId,
    required SaveBusinessLocationInput input,
  }) async {
    final trimmedBusinessId = businessId.trim();
    final trimmedLocationId = locationId.trim();
    if (trimmedBusinessId.isEmpty || trimmedLocationId.isEmpty) {
      throw ArgumentError('businessId and locationId must not be empty.');
    }

    final response = await _apiClient.patchJsonAuthenticated<Object?>(
      path:
          '/businesses/${Uri.encodeComponent(trimmedBusinessId)}'
          '/locations/${Uri.encodeComponent(trimmedLocationId)}',
      data: <String, Object?>{
        'country_code': input.countryCode,
        'administrative_area': _nullableTrim(input.administrativeArea),
        'locality': _nullableTrim(input.locality),
        'district': _nullableTrim(input.district),
        'street_address': _nullableTrim(input.streetAddress),
        'address_notes': _nullableTrim(input.addressNotes),
        'latitude': input.latitude,
        'longitude': input.longitude,
      },
    );
    return _mapRawResponse(response.data);
  }

  @override
  Future<BusinessLocationEntity> createPrimaryLocation({
    required String businessId,
    required SaveBusinessLocationInput input,
  }) async {
    final request = CreateBusinessLocationRequest(
      (b) => b
        ..name = 'الفرع الرئيسي'
        ..type = CreateBusinessLocationRequestTypeEnum.branch
        ..timezone = 'Asia/Aden'
        ..countryCode = input.countryCode
        ..administrativeArea = _nullableTrim(input.administrativeArea)
        ..locality = _nullableTrim(input.locality)
        ..district = _nullableTrim(input.district)
        ..streetAddress = _nullableTrim(input.streetAddress)
        ..addressNotes = _nullableTrim(input.addressNotes)
        ..latitude = input.latitude
        ..longitude = input.longitude,
    );

    final authExtra = _apiClient.captureProtectedRequestAuthExtra();
    final response = await _apiClient.businessLocations.businessLocationStore(
      business: businessId,
      createBusinessLocationRequest: request,
      extra: authExtra,
    );
    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);
    final resource = response.data?.data;
    if (resource == null) {
      throw StateError('Empty location response from server.');
    }
    return _mapResource(resource);
  }

  BusinessLocationEntity _mapResource(BusinessLocationResource resource) {
    return BusinessLocationEntity(
      id: resource.id,
      name: resource.name,
      type: resource.type,
      timezone: resource.timezone,
      countryCode: resource.address.countryCode,
      administrativeArea: resource.address.administrativeArea,
      locality: resource.address.locality,
      district: resource.address.district,
      streetAddress: resource.address.streetAddress,
      addressNotes: resource.address.notes,
      latitude: resource.coordinates.latitude?.toDouble(),
      longitude: resource.coordinates.longitude?.toDouble(),
      isPrimary: resource.isPrimary,
    );
  }

  BusinessLocationEntity _mapRawResponse(Object? body) {
    if (body is! Map<String, dynamic>) {
      throw StateError('Invalid location response payload.');
    }
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw StateError('Missing location data in response.');
    }
    final address = data['address'] is Map<String, dynamic>
        ? data['address'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final coordinates = data['coordinates'] is Map<String, dynamic>
        ? data['coordinates'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final id = data['id'];
    if (id is! String || id.trim().isEmpty) {
      throw StateError('Missing location id in response.');
    }

    return BusinessLocationEntity(
      id: id,
      name: data['name'] as String? ?? 'الفرع الرئيسي',
      type: data['type'] as String? ?? 'branch',
      timezone: data['timezone'] as String? ?? 'Asia/Aden',
      countryCode: address['country_code'] as String? ?? 'YE',
      administrativeArea: address['administrative_area'] as String?,
      locality: address['locality'] as String?,
      district: address['district'] as String?,
      streetAddress: address['street_address'] as String?,
      addressNotes: address['notes'] as String?,
      latitude: (coordinates['latitude'] as num?)?.toDouble(),
      longitude: (coordinates['longitude'] as num?)?.toDouble(),
      isPrimary: data['is_primary'] as bool? ?? false,
    );
  }

  String? _nullableTrim(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}

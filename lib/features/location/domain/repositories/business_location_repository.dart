import '../entities/business_location_entity.dart';

abstract interface class BusinessLocationRepository {
  Future<BusinessLocationEntity?> fetchPrimaryLocation(String businessId);

  Future<BusinessLocationEntity> savePrimaryLocation({
    required String businessId,
    required BusinessLocationEntity? existingLocation,
    required SaveBusinessLocationInput input,
  });
}

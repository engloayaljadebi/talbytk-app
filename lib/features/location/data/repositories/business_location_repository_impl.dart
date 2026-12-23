import '../../domain/entities/business_location_entity.dart';
import '../../domain/repositories/business_location_repository.dart';
import '../datasources/remote/business_location_remote_datasource.dart';

final class BusinessLocationRepositoryImpl
    implements BusinessLocationRepository {
  const BusinessLocationRepositoryImpl(this._remoteDataSource);

  final BusinessLocationRemoteDataSource _remoteDataSource;

  @override
  Future<BusinessLocationEntity?> fetchPrimaryLocation(
    String businessId,
  ) async {
    final locations = await _remoteDataSource.fetchLocations(businessId);
    if (locations.isEmpty) {
      return null;
    }
    for (final location in locations) {
      if (location.isPrimary) {
        return location;
      }
    }
    return locations.first;
  }

  @override
  Future<BusinessLocationEntity> savePrimaryLocation({
    required String businessId,
    required BusinessLocationEntity? existingLocation,
    required SaveBusinessLocationInput input,
  }) {
    if (existingLocation != null && existingLocation.id.isNotEmpty) {
      return _remoteDataSource.updateLocation(
        businessId: businessId,
        locationId: existingLocation.id,
        input: input,
      );
    }
    return _remoteDataSource.createPrimaryLocation(
      businessId: businessId,
      input: input,
    );
  }
}

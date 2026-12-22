import '../../domain/entities/selected_location.dart';
import '../../domain/repositories/geocoding_repository.dart';
import '../datasources/remote/geocoding_remote_datasource.dart';

final class GeocodingRepositoryImpl implements GeocodingRepository {
  const GeocodingRepositoryImpl(this._remoteDataSource);

  final GeocodingRemoteDataSource _remoteDataSource;

  @override
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return _remoteDataSource.reverseGeocode(
      latitude: latitude,
      longitude: longitude,
    );
  }
}

import '../entities/selected_location.dart';
import '../repositories/geocoding_repository.dart';

final class ReverseGeocodeUseCase {
  const ReverseGeocodeUseCase(this._repository);

  final GeocodingRepository _repository;

  Future<SelectedLocation> call({
    required double latitude,
    required double longitude,
  }) {
    return _repository.reverseGeocode(
      latitude: latitude,
      longitude: longitude,
    );
  }
}

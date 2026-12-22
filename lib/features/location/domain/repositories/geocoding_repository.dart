import '../entities/selected_location.dart';

abstract interface class GeocodingRepository {
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  });
}

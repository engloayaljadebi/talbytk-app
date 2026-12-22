import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/network/network_providers.dart';

import '../../data/datasources/remote/geocoding_remote_datasource.dart';
import '../../data/repositories/geocoding_repository_impl.dart';
import '../../data/services/device_location_service.dart';
import '../../domain/repositories/geocoding_repository.dart';
import '../../domain/usecases/reverse_geocode_usecase.dart';

/// Optional contact email passed via `--dart-define=OSM_CONTACT_EMAIL=...`.
/// Never hardcoded inside source code.
const String _osmContactEmail = String.fromEnvironment('OSM_CONTACT_EMAIL');

final osmTileUserAgentProvider = Provider<String>((ref) {
  final email = _osmContactEmail.trim();
  if (email.isEmpty) {
    return 'TalbytkApp/1.0';
  }
  return 'TalbytkApp/1.0 ($email)';
});

final geocodingRemoteDataSourceProvider = Provider<GeocodingRemoteDataSource>(
  (ref) => GeocodingRemoteDataSourceImpl(ref.watch(generatedApiClientProvider)),
);

final geocodingRepositoryProvider = Provider<GeocodingRepository>(
  (ref) => GeocodingRepositoryImpl(ref.watch(geocodingRemoteDataSourceProvider)),
);

final reverseGeocodeUseCaseProvider = Provider<ReverseGeocodeUseCase>(
  (ref) => ReverseGeocodeUseCase(ref.watch(geocodingRepositoryProvider)),
);

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => const GeolocatorDeviceLocationService(),
);

import 'package:geolocator/geolocator.dart';

enum DeviceLocationStatus {
  granted,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  failed,
}

final class DeviceLocationResult {
  const DeviceLocationResult({
    required this.status,
    this.latitude,
    this.longitude,
  });

  final DeviceLocationStatus status;
  final double? latitude;
  final double? longitude;

  bool get hasPosition =>
      status == DeviceLocationStatus.granted &&
      latitude != null &&
      longitude != null;
}

abstract interface class DeviceLocationService {
  Future<DeviceLocationResult> getCurrentLocation();

  /// Opens the device's system location (GPS) settings screen.
  Future<bool> openLocationSettings();

  /// Opens the app's permission settings screen.
  Future<bool> openAppSettings();
}

final class GeolocatorDeviceLocationService implements DeviceLocationService {
  const GeolocatorDeviceLocationService();

  @override
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<DeviceLocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const DeviceLocationResult(
          status: DeviceLocationStatus.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        return const DeviceLocationResult(
          status: DeviceLocationStatus.permissionDeniedForever,
        );
      }

      if (permission == LocationPermission.denied) {
        return const DeviceLocationResult(
          status: DeviceLocationStatus.permissionDenied,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return DeviceLocationResult(
        status: DeviceLocationStatus.granted,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return const DeviceLocationResult(status: DeviceLocationStatus.failed);
    }
  }
}

import 'yemen_governorates.dart';

/// Selected business location returned by the map picker screen.
final class SelectedLocation {
  const SelectedLocation({
    required this.latitude,
    required this.longitude,
    this.countryCode,
    this.administrativeArea,
    this.locality,
    this.district,
    this.streetAddress,
  });

  final double latitude;
  final double longitude;
  final String? countryCode;
  final String? administrativeArea;
  final String? locality;
  final String? district;
  final String? streetAddress;

  /// True only when the point is clearly outside Yemen:
  /// - If `country_code` is provided and is not `'YE'`.
  /// - If `country_code` is `null` (e.g. sea/unmapped) AND coordinates are
  ///   outside Yemen's bounding box.
  bool get isOutsideYemen {
    final code = countryCode?.trim().toUpperCase();
    if (code != null && code.isNotEmpty) {
      return code != 'YE';
    }
    return !isWithinYemenBounds(latitude, longitude);
  }

  /// True when the user must fill governorate and/or locality manually.
  bool get needsManualAddress {
    final gov = administrativeArea?.trim() ?? '';
    final loc = locality?.trim() ?? '';
    return gov.isEmpty || loc.isEmpty;
  }

  String get formattedSummary {
    final parts = <String>[
      if ((administrativeArea?.trim() ?? '').isNotEmpty)
        administrativeArea!.trim(),
      if ((locality?.trim() ?? '').isNotEmpty &&
          locality!.trim() != administrativeArea?.trim())
        locality!.trim(),
      if ((district?.trim() ?? '').isNotEmpty &&
          district!.trim() != locality?.trim())
        district!.trim(),
      if ((streetAddress?.trim() ?? '').isNotEmpty) streetAddress!.trim(),
    ];
    if (parts.isEmpty) {
      return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
    }
    return parts.join(' - ');
  }

  SelectedLocation copyWith({
    double? latitude,
    double? longitude,
    String? countryCode,
    String? administrativeArea,
    String? locality,
    String? district,
    String? streetAddress,
    bool clearAddress = false,
  }) {
    return SelectedLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      countryCode: clearAddress ? null : (countryCode ?? this.countryCode),
      administrativeArea: clearAddress
          ? null
          : (administrativeArea ?? this.administrativeArea),
      locality: clearAddress ? null : (locality ?? this.locality),
      district: clearAddress ? null : (district ?? this.district),
      streetAddress: clearAddress ? null : (streetAddress ?? this.streetAddress),
    );
  }
}

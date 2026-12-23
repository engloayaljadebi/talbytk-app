import 'selected_location.dart';

final class BusinessLocationEntity {
  const BusinessLocationEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.timezone,
    required this.countryCode,
    this.administrativeArea,
    this.locality,
    this.district,
    this.streetAddress,
    this.addressNotes,
    this.latitude,
    this.longitude,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String type;
  final String timezone;
  final String countryCode;
  final String? administrativeArea;
  final String? locality;
  final String? district;
  final String? streetAddress;
  final String? addressNotes;
  final double? latitude;
  final double? longitude;
  final bool isPrimary;

  bool get hasCoordinates => latitude != null && longitude != null;

  String get formattedAddress {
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
    if (parts.isNotEmpty) {
      return parts.join(' - ');
    }
    if (hasCoordinates) {
      return '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}';
    }
    return 'لم يتم تحديد العنوان بعد';
  }

  /// Free Google Maps search URL (requires no API key or billing).
  String? get googleMapsViewUrl {
    if (!hasCoordinates) {
      return null;
    }
    final lat = latitude!.toStringAsFixed(6);
    final lng = longitude!.toStringAsFixed(6);
    return 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
  }

  /// Free Google Maps directions URL (requires no API key or billing).
  String? get googleMapsDirectionsUrl {
    if (!hasCoordinates) {
      return null;
    }
    final lat = latitude!.toStringAsFixed(6);
    final lng = longitude!.toStringAsFixed(6);
    return 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';
  }

  /// WhatsApp-style share message containing business name, address, landmark,
  /// and direct Google Maps link.
  String buildShareMessage(String businessName) {
    final lines = <String>[
      'موقع $businessName',
      if (formattedAddress.isNotEmpty &&
          formattedAddress != 'لم يتم تحديد العنوان بعد')
        'العنوان: $formattedAddress',
      if ((addressNotes?.trim() ?? '').isNotEmpty)
        'علامة مميزة: ${addressNotes!.trim()}',
      if (googleMapsViewUrl != null) 'خرائط قوقل: $googleMapsViewUrl',
    ];
    return lines.join('\n');
  }

  SelectedLocation? toSelectedLocation() {
    if (!hasCoordinates) {
      return null;
    }
    return SelectedLocation(
      latitude: latitude!,
      longitude: longitude!,
      countryCode: countryCode,
      administrativeArea: administrativeArea,
      locality: locality,
      district: district,
      streetAddress: streetAddress,
    );
  }
}

final class SaveBusinessLocationInput {
  const SaveBusinessLocationInput({
    required this.latitude,
    required this.longitude,
    required this.countryCode,
    this.administrativeArea,
    this.locality,
    this.district,
    this.streetAddress,
    this.addressNotes,
  });

  final double latitude;
  final double longitude;
  final String countryCode;
  final String? administrativeArea;
  final String? locality;
  final String? district;
  final String? streetAddress;
  final String? addressNotes;
}

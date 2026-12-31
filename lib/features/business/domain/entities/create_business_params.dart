final class CreateBusinessParams {
  const CreateBusinessParams({
    required this.name,
    required this.categoryId,
    required this.accountType,
    required this.locationName,
    required this.locationType,
    required this.countryCode,
    required this.timezone,
    required this.administrativeArea,
    required this.locality,
    this.district,
    this.streetAddress,
    this.addressNotes,
    this.latitude,
    this.longitude,
  });

  final String name;
  final String categoryId;
  final String accountType; // 'shop' or 'supplier'
  final String locationName;
  final String locationType; // 'store' or 'warehouse'
  final String countryCode;
  final String timezone;
  final String administrativeArea;
  final String locality;
  final String? district;
  final String? streetAddress;
  final String? addressNotes;
  final double? latitude;
  final double? longitude;

  Map<String, Object?> toJson() {
    final location = <String, Object?>{
      'name': locationName.trim(),
      'type': locationType,
      'timezone': timezone,
      'country_code': countryCode.toUpperCase(),
      'administrative_area': administrativeArea.trim(),
      'locality': locality.trim(),
      if (district != null && district!.trim().isNotEmpty)
        'district': district!.trim(),
      if (streetAddress != null && streetAddress!.trim().isNotEmpty)
        'street_address': streetAddress!.trim(),
      if (addressNotes != null && addressNotes!.trim().isNotEmpty)
        'address_notes': addressNotes!.trim(),
      if (latitude != null && longitude != null) ...<String, Object?>{
        'latitude': latitude,
        'longitude': longitude,
      },
    };

    return <String, Object?>{
      'name': name.trim(),
      'category_ids': <String>[categoryId],
      'capabilities': <String>[accountType],
      'location': location,
    };
  }
}

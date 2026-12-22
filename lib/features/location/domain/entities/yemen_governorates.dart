/// Canonical list of the 22 Yemeni governorates matching server validation
/// and `GovernorateNormalizer.php`.
const List<String> kYemenGovernorates = <String>[
  'أمانة العاصمة',
  'صنعاء',
  'عدن',
  'تعز',
  'الحديدة',
  'إب',
  'ذمار',
  'حضرموت',
  'حجة',
  'صعدة',
  'عمران',
  'المحويت',
  'ريمة',
  'البيضاء',
  'مأرب',
  'الجوف',
  'شبوة',
  'أبين',
  'لحج',
  'الضالع',
  'المهرة',
  'سقطرى',
];

/// Default fallback center: Sana'a, Yemen.
const double kSanaaLatitude = 15.3694;
const double kSanaaLongitude = 44.1910;

/// Approximate bounding box covering mainland Yemen and Socotra.
/// Used only when `country_code` is null (e.g., coastal or sea coordinates).
bool isWithinYemenBounds(double latitude, double longitude) {
  return latitude >= 12.1 &&
      latitude <= 19.0 &&
      longitude >= 41.8 &&
      longitude <= 54.6;
}

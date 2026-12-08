final class BusinessEntity {
  const BusinessEntity({
    required this.id,
    required this.name,
    this.legalName,
    this.description,
    this.location,
    this.roleCodes = const [],
  });

  final String id;
  final String name;
  final String? legalName;
  final String? description;
  final String? location;
  final List<String> roleCodes;

  bool get isAttendanceManagerOrOwner =>
      roleCodes.contains('owner') || roleCodes.contains('manager');
}

import 'package:talbytk_api/talbytk_api.dart';

import '../../domain/entities/business_entity.dart';

abstract final class BusinessMapper {
  static BusinessEntity toEntity(BusinessResource resource) {
    final resolvedLegalName = _clean(resource.legalName);
    final resolvedDescription = _clean(resource.description);
    final resolvedLocation = _resolveLocation(resource.primaryLocation);
    final roleCodes = _resolveRoleCodes(resource.membership);
    final openStatus = resource.openStatus;

    return BusinessEntity(
      id: resource.id,
      name: resource.name,
      legalName: resolvedLegalName,
      description: resolvedDescription,
      location: resolvedLocation,
      roleCodes: roleCodes,
      followersCount: resource.followersCount,
      isOpen: openStatus?.isOpen,
      hasBusinessHours: openStatus?.hasHours ?? false,
    );
  }

  static List<String> _resolveRoleCodes(BusinessResourceMembership? membership) {
    if (membership == null) {
      return const [];
    }
    final codes = <String>[];
    for (final role in membership.roles) {
      if (role == null) continue;
      final value = role.isString ? role.asString : role.value.toString();
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) {
        codes.add(trimmed);
      }
    }
    return List<String>.unmodifiable(codes);
  }

  static String? _clean(String? value) {
    final normalized = value?.trim();

    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  static String? _resolveLocation(BusinessLocationResource? primaryLocation) {
    final address = primaryLocation?.address;

    if (address == null) {
      return null;
    }

    final parts = <String>[
      address.streetAddress?.trim() ?? '',
      address.district?.trim() ?? '',
      address.locality?.trim() ?? '',
      address.administrativeArea?.trim() ?? '',
      address.countryCode.trim(),
    ].where((part) => part.isNotEmpty).toList();

    return parts.isEmpty ? null : parts.join(', ');
  }
}

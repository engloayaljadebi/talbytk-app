/// DTOs for sector-scoped Product Categories and Dynamic Attributes.
class ProductCategoryDto {
  const ProductCategoryDto({
    required this.id,
    required this.businessCategoryId,
    required this.code,
    required this.nameAr,
    this.parentId,
    this.sortOrder = 0,
  });

  factory ProductCategoryDto.fromJson(Map<String, dynamic> json) {
    return ProductCategoryDto(
      id: _requiredString(json, 'id'),
      businessCategoryId: _nullableString(json, 'business_category_id'),
      parentId: _nullableString(json, 'parent_id'),
      code: _requiredString(json, 'code'),
      nameAr: _requiredString(json, 'name_ar'),
      sortOrder: _optionalInt(json, 'sort_order'),
    );
  }

  final String id;
  final String? businessCategoryId;
  final String? parentId;
  final String code;
  final String nameAr;
  final int sortOrder;
}

class ProductAttributeOptionDto {
  const ProductAttributeOptionDto({
    required this.id,
    required this.code,
    required this.labelAr,
    this.sortOrder = 0,
  });

  factory ProductAttributeOptionDto.fromJson(Map<String, dynamic> json) {
    return ProductAttributeOptionDto(
      id: _requiredString(json, 'id'),
      code: _requiredString(json, 'code'),
      labelAr: _requiredString(json, 'label_ar'),
      sortOrder: _optionalInt(json, 'sort_order'),
    );
  }

  final String id;
  final String code;
  final String labelAr;
  final int sortOrder;
}

class ProductAttributeDto {
  const ProductAttributeDto({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.dataType,
    required this.scope,
    this.unit,
    this.isRequired = false,
    this.isFilterable = false,
    this.options = const [],
  });

  factory ProductAttributeDto.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions
            .whereType<Map<String, dynamic>>()
            .map(ProductAttributeOptionDto.fromJson)
            .toList(growable: false)
        : const <ProductAttributeOptionDto>[];

    return ProductAttributeDto(
      id: _requiredString(json, 'id'),
      code: _requiredString(json, 'code'),
      nameAr: _requiredString(json, 'name_ar'),
      dataType: _requiredString(json, 'data_type'),
      unit: _nullableString(json, 'unit'),
      isRequired: json['is_required'] == true,
      isFilterable: json['is_filterable'] == true,
      scope: _nullableString(json, 'scope') ?? 'global',
      options: options,
    );
  }

  final String id;
  final String code;
  final String nameAr;
  final String dataType;
  final String? unit;
  final bool isRequired;
  final bool isFilterable;
  final String scope;
  final List<ProductAttributeOptionDto> options;
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key]?.toString().trim() ?? '';
  if (value.isEmpty) {
    throw FormatException('Missing required catalog field: $key');
  }
  return value;
}

String? _nullableString(Map<String, dynamic> json, String key) {
  final value = json[key]?.toString().trim();
  if (value == null || value.isEmpty) {
    return null;
  }
  return value;
}

int _optionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

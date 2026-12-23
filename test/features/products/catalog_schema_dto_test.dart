import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/products/data/dto/catalog_schema_dto.dart';
import 'package:talbytk/features/products/data/dto/products_dto.dart';

void main() {
  test('ProductDto remains backward compatible with legacy payloads', () {
    final dto = ProductDto.fromJson({
      'id': 'p-1',
      'name': 'Legacy Phone',
      'price': 199.5,
      'category': 'هواتف',
      'brand': 'BrandX',
      'is_available': true,
    });

    expect(dto.id, 'p-1');
    expect(dto.category, 'هواتف');
    expect(dto.productCategoryId, isNull);
    expect(dto.productCategoryName, isNull);
    expect(dto.attributes, isEmpty);
  });

  test('ProductDto parses optional catalog category and attributes', () {
    final dto = ProductDto.fromJson({
      'id': 'p-2',
      'name': 'Charger 65W',
      'price': 25,
      'category': 'شواحن',
      'brand': 'Anker',
      'is_available': true,
      'product_category_id': 'cat-1',
      'product_category_name': 'شواحن',
      'attributes': [
        {
          'attribute_id': 'attr-1',
          'code': 'wattage',
          'name_ar': 'القدرة',
          'data_type': 'select',
          'value': {'id': 'opt-1', 'code': 'w_65', 'label_ar': '65W'},
        },
      ],
    });

    expect(dto.productCategoryId, 'cat-1');
    expect(dto.productCategoryName, 'شواحن');
    expect(dto.attributes, hasLength(1));
    expect(dto.attributes.first['code'], 'wattage');
  });

  test('Catalog schema DTOs parse categories and attributes with options', () {
    final category = ProductCategoryDto.fromJson({
      'id': 'cat-1',
      'business_category_id': 'biz-cat-1',
      'parent_id': null,
      'code': 'chargers',
      'name_ar': 'شواحن',
      'sort_order': 2,
    });
    expect(category.code, 'chargers');
    expect(category.sortOrder, 2);

    final attr = ProductAttributeDto.fromJson({
      'id': 'attr-1',
      'code': 'wattage',
      'name_ar': 'القدرة',
      'data_type': 'select',
      'unit': 'W',
      'is_required': true,
      'is_filterable': true,
      'scope': 'product_category',
      'options': [
        {'id': 'opt-1', 'code': 'w_65', 'label_ar': '65W', 'sort_order': 1},
      ],
    });
    expect(attr.isRequired, isTrue);
    expect(attr.options, hasLength(1));
    expect(attr.options.first.labelAr, '65W');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/products/data/datasources/products_datasource.dart';
import 'package:talbytk/features/products/data/models/products_model.dart';
import 'package:talbytk/features/products/data/repositories/products_repository_impl.dart';
import 'package:talbytk/features/products/domain/usecases/products_usecase.dart';
import 'package:talbytk/features/products/presentation/controllers/products_controller.dart';
import 'package:talbytk/features/products/presentation/state/products_state.dart';

void main() {
  late ProductsController controller;

  setUp(() {
    final repository = ProductsRepositoryImpl(
      _FakeProductsDataSource(const [
        ProductModel(
          id: 'product-1',
          name: 'شاحن سريع',
          price: 4500,
          imageUrl: '',
          category: 'شواحن',
          brand: 'Samsung',
          isAvailable: true,
          supplierGovernorate: 'صنعاء',
        ),
        ProductModel(
          id: 'product-2',
          name: 'سماعة',
          price: 15000,
          imageUrl: '',
          category: 'سماعات',
          brand: 'Apple',
          isAvailable: false,
          supplierGovernorate: 'أمانة العاصمة',
        ),
        ProductModel(
          id: 'product-3',
          name: 'كابل شحن',
          price: 2000,
          imageUrl: '',
          category: 'شواحن',
          brand: 'Samsung',
          isAvailable: true,
          supplierGovernorate: ' صنعاء ',
        ),
        ProductModel(
          id: 'product-4',
          name: 'غطاء هاتف',
          price: 1000,
          imageUrl: '',
          category: 'إكسسوارات',
          brand: 'Other',
          isAvailable: true,
          supplierGovernorate: '   ',
        ),
      ]),
    );

    controller = ProductsController(
      ProductsUseCase(repository),
      autoLoad: false,
    );
  });

  tearDown(() => controller.dispose());

  test('loads products through the injected use case', () async {
    await controller.loadProducts();

    expect(controller.state.isLoading, isFalse);
    expect(controller.state.products, hasLength(4));
    expect(controller.categories, ['إكسسوارات', 'سماعات', 'شواحن']);
    expect(controller.brands, ['Apple', 'Other', 'Samsung']);
    expect(controller.governorates, ['أمانة العاصمة', 'صنعاء']);
  });

  test('applies search and availability filters to loaded products', () async {
    await controller.loadProducts();

    controller.search('شاحن');
    expect(controller.state.products.single.id, 'product-1');

    controller.search('');
    controller.applyFilters(
      category: '',
      brand: '',
      availability: ProductAvailabilityFilter.unavailable,
      minPrice: controller.minimumPrice,
      maxPrice: controller.maximumPrice,
    );

    expect(controller.state.products.single.id, 'product-2');
  });

  test('filters by governorate alone, combined, and clears properly', () async {
    await controller.loadProducts();

    expect(controller.hasActiveFilters, isFalse);

    controller.applyFilters(
      category: '',
      brand: '',
      governorate: 'صنعاء',
      availability: ProductAvailabilityFilter.all,
      minPrice: controller.minimumPrice,
      maxPrice: controller.maximumPrice,
    );

    expect(controller.hasActiveFilters, isTrue);
    expect(
      controller.state.products.map((product) => product.id).toList(),
      ['product-1', 'product-3'],
    );

    controller.applyFilters(
      category: 'شواحن',
      brand: 'Samsung',
      governorate: 'صنعاء',
      availability: ProductAvailabilityFilter.available,
      minPrice: 3000,
      maxPrice: 6000,
    );

    expect(controller.state.products.single.id, 'product-1');

    controller.clearFilters();
    expect(controller.state.selectedGovernorate, '');
    expect(controller.hasActiveFilters, isFalse);
    expect(controller.state.products, hasLength(4));

    controller.search('شاحن');
    controller.applyFilters(
      category: '',
      brand: '',
      governorate: 'أمانة العاصمة',
      availability: ProductAvailabilityFilter.all,
      minPrice: controller.minimumPrice,
      maxPrice: controller.maximumPrice,
    );
    expect(controller.state.products, isEmpty);

    controller.clearAll();
    expect(controller.state.search, '');
    expect(controller.state.selectedGovernorate, '');
    expect(controller.hasActiveFilters, isFalse);
    expect(controller.state.products, hasLength(4));
  });
}

class _FakeProductsDataSource implements ProductsDataSource {
  const _FakeProductsDataSource(this.products);

  final List<ProductModel> products;

  @override
  Future<List<ProductModel>> getProducts() async => products;
}

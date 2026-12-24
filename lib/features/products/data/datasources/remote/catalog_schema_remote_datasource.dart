import 'package:dio/dio.dart';
import 'package:talbytk/core/network/generated_api_client.dart';

import '../../dto/catalog_schema_dto.dart';

/// Fetches sector-scoped product categories and dynamic attributes from the
/// Laravel E4-B read API without modifying the generated OpenAPI package.
final class CatalogSchemaRemoteDataSource {
  CatalogSchemaRemoteDataSource(this._apiClient);

  final GeneratedApiClient _apiClient;

  Future<List<ProductCategoryDto>> getAllActiveCategories() async {
    final authExtra = _apiClient.captureProtectedRequestAuthExtra();
    final response = await _apiClient.client.dio.get<Map<String, dynamic>>(
      '/product-categories',
      options: Options(extra: authExtra),
    );
    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

    final rawList = response.data?['data'];
    if (rawList is! List) {
      return const [];
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ProductCategoryDto.fromJson)
        .toList(growable: false);
  }

  Future<List<ProductCategoryDto>> getCategories(String businessId) async {
    final normalizedBusinessId = businessId.trim();
    if (normalizedBusinessId.isEmpty) {
      throw ArgumentError('Business ID is required to load product categories.');
    }

    final authExtra = _apiClient.captureProtectedRequestAuthExtra();
    final response = await _apiClient.client.dio.get<Map<String, dynamic>>(
      '/businesses/$normalizedBusinessId/product-categories',
      options: Options(extra: authExtra),
    );
    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

    final rawList = response.data?['data'];
    if (rawList is! List) {
      return const [];
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ProductCategoryDto.fromJson)
        .toList(growable: false);
  }

  Future<List<ProductAttributeDto>> getAttributes({
    required String businessId,
    required String productCategoryId,
  }) async {
    final normalizedBusinessId = businessId.trim();
    final normalizedCategoryId = productCategoryId.trim();
    if (normalizedBusinessId.isEmpty || normalizedCategoryId.isEmpty) {
      throw ArgumentError(
        'Business ID and Product Category ID are required to load attributes.',
      );
    }

    final authExtra = _apiClient.captureProtectedRequestAuthExtra();
    final response = await _apiClient.client.dio.get<Map<String, dynamic>>(
      '/businesses/$normalizedBusinessId/product-categories/$normalizedCategoryId/attributes',
      options: Options(extra: authExtra),
    );
    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

    final rawList = response.data?['data'];
    if (rawList is! List) {
      return const [];
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ProductAttributeDto.fromJson)
        .toList(growable: false);
  }
}

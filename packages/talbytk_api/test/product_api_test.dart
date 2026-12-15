import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for ProductApi
void main() {
  final instance = TalbytkApi().getProductApi();

  group(ProductApi, () {
    //Future<ProductIndex200Response> productBusinessIndex(String business, { int page, int perPage }) async
    test('test productBusinessIndex', () async {
      // TODO
    });

    //Future productDestroy(String business, String product, int expectedVersion) async
    test('test productDestroy', () async {
      // TODO
    });

    //Future<ProductIndex200Response> productIndex({ int page, int perPage }) async
    test('test productIndex', () async {
      // TODO
    });

    //Future<ProductStore201Response> productStore(String business, String idempotencyKey, String name, String category, num price, int quantity, bool isAvailable, { String brand, String description, MultipartFile image }) async
    test('test productStore', () async {
      // TODO
    });

    //Future<ProductStore201Response> productUpdate(String business, String product, UpdateProductRequest updateProductRequest) async
    test('test productUpdate', () async {
      // TODO
    });

    //Future<ProductStore201Response> productUpdateImage(String business, String product, int expectedVersion, MultipartFile image) async
    test('test productUpdateImage', () async {
      // TODO
    });

  });
}

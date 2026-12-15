import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';

// tests for CreateOrderRequestItemsInner
void main() {
  final instance = CreateOrderRequestItemsInnerBuilder();
  // TODO add properties to the builder and call build()

  group(CreateOrderRequestItemsInner, () {
    // Omitted or null means catalog. The value is intentionally not injected into the validated data so that the idempotency payload hash of existing clients stays unchanged.
    // String itemType
    test('to test the property `itemType`', () async {
      // TODO
    });

    // Catalog items only. Product existence is commercial state and must be validated after idempotency replay lookup inside OrderService.
    // String productId
    test('to test the property `productId`', () async {
      // TODO
    });

    // int quantity
    test('to test the property `quantity`', () async {
      // TODO
    });

    // Catalog items only. This is the price Flutter observed when the user confirmed. Laravel compares it with Product.price and never stores it as the authoritative order price.
    // num expectedUnitPrice
    test('to test the property `expectedUnitPrice`', () async {
      // TODO
    });

    // Catalog items only. This is a concurrency expectation, not the authoritative supplier. Laravel resolves the real supplier from Product.
    // String expectedSupplierId
    test('to test the property `expectedSupplierId`', () async {
      // TODO
    });

    // Manual items only. The name is stored in order_items.product_name and the price in order_items.unit_price. A manual item has one price only.
    // String name
    test('to test the property `name`', () async {
      // TODO
    });

    // num unitPrice
    test('to test the property `unitPrice`', () async {
      // TODO
    });

    // String unit
    test('to test the property `unit`', () async {
      // TODO
    });

    // String note
    test('to test the property `note`', () async {
      // TODO
    });

  });
}

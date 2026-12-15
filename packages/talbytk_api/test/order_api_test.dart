import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for OrderApi
void main() {
  final instance = TalbytkApi().getOrderApi();

  group(OrderApi, () {
    // Return orders owned by the authenticated customer
    //
    //Future<OrderIndex200Response> orderIndex({ int page, int perPage }) async
    test('test orderIndex', () async {
      // TODO
    });

    // Create a new order for the authenticated user
    //
    // Retry with the same Idempotency-Key and payload.  The API returns the existing order with HTTP 201.  Reusing the key for a different payload returns HTTP 409.
    //
    //Future<OrderStore201Response> orderStore(String idempotencyKey, CreateOrderRequest createOrderRequest) async
    test('test orderStore', () async {
      // TODO
    });

  });
}

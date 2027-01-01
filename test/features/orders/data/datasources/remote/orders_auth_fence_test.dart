import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/orders/data/datasources/remote/orders_remote_datasource.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';

class _SwitchTokenAdapter implements HttpClientAdapter {
  _SwitchTokenAdapter(this.onFetch);

  final Future<ResponseBody> Function() onFetch;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch();
}

void main() {
  test('getOrdersPage rejects stale response after token switch', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    addTearDown(() => apiClient.client.dio.close(force: true));

    apiClient.client.dio.httpClientAdapter = _SwitchTokenAdapter(() async {
      apiClient.setAccessToken('token-b');
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{
          'data': <Object?>[],
          'meta': <String, Object?>{
            'current_page': 1,
            'last_page': 1,
            'per_page': 20,
            'total': 0,
          },
        }),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    });

    apiClient.setAccessToken('token-a');
    final remote = OrdersRemoteDataSource(generatedApiClient: apiClient);

    await expectLater(
      () => remote.getOrdersPage(page: 1),
      throwsA(isA<StateError>()),
    );
  });

  test('createOrder rejects stale response after token switch', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    addTearDown(() => apiClient.client.dio.close(force: true));

    apiClient.client.dio.httpClientAdapter = _SwitchTokenAdapter(() async {
      apiClient.setAccessToken('token-b');
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{
          'data': <String, Object?>{
            'id': '55555555-5555-4555-8555-555555555555',
            'order_number': 'ORD-1',
            'buyer_business_id': '22222222-2222-4222-8222-222222222222',
            'buyer_business_name': 'Buyer',
            'status': 'pending',
            'aggregate_status': 'pending_responses',
            'notes': null,
            'items': <Object?>[],
            'recipients': <Object?>[],
            'created_at': '2027-01-01T00:00:00Z',
            'updated_at': '2027-01-01T00:00:00Z',
          },
        }),
        201,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    });

    apiClient.setAccessToken('token-a');
    final remote = OrdersRemoteDataSource(generatedApiClient: apiClient);

    await expectLater(
      () => remote.createOrder(
        CreateOrderModel(
          idempotencyKey: '11111111-1111-4111-8111-111111111111',
          buyerBusinessId: '22222222-2222-4222-8222-222222222222',
          supplierIds: const <String>['33333333-3333-4333-8333-333333333333'],
          items: const <OrderItemModel>[
            OrderItemModel(
              productId: '44444444-4444-4444-8444-444444444444',
              productName: 'Sample',
              supplierId: '33333333-3333-4333-8333-333333333333',
              supplierName: 'Supplier',
              unitPrice: 10.0,
              quantity: 1,
            ),
          ],
        ),
      ),
      throwsA(isA<StateError>()),
    );
  });
}

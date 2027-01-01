import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/network/generated_api_client.dart';

class _FixedStatusAdapter implements HttpClientAdapter {
  _FixedStatusAdapter(this.statusCode);

  final int statusCode;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{'message': 'Unauthenticated.'}),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }
}

void main() {
  test('triggers onSessionExpired on 401 for protected request without auth extra', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    apiClient.client.dio.httpClientAdapter = _FixedStatusAdapter(401);
    apiClient.setAccessToken('current-token');

    var expiredCount = 0;
    apiClient.onSessionExpired = () => expiredCount++;

    await expectLater(
      () => apiClient.notifications.notificationIndex(),
      throwsA(isA<DioException>()),
    );

    expect(expiredCount, 1);
  });

  test('does NOT trigger onSessionExpired on 401 from /auth/login', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    apiClient.client.dio.httpClientAdapter = _FixedStatusAdapter(401);
    apiClient.setAccessToken('current-token');

    var expiredCount = 0;
    apiClient.onSessionExpired = () => expiredCount++;

    await expectLater(
      () => apiClient.client.dio.post<Object?>('/api/v1/auth/login'),
      throwsA(isA<DioException>()),
    );

    expect(expiredCount, 0);
  });

  test('triggers onSessionExpired on 401 for protected request WITH auth extra', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    apiClient.client.dio.httpClientAdapter = _FixedStatusAdapter(401);
    apiClient.setAccessToken('current-token');

    var expiredCount = 0;
    apiClient.onSessionExpired = () => expiredCount++;

    await expectLater(
      () => apiClient.getJsonAuthenticated(path: '/api/v1/auth/me'),
      throwsA(isA<DioException>()),
    );

    expect(expiredCount, 1);
  });
}

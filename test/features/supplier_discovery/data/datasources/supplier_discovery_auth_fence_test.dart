import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/supplier_discovery/data/datasources/local/supplier_discovery_local_datasource.dart';
import 'package:talbytk/features/supplier_discovery/data/datasources/remote/supplier_discovery_remote_datasource.dart';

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
  test('local supplier discovery rejects empty userId on replace and returns empty on read', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final local = SupplierDiscoveryLocalDataSource(db);

    await expectLater(
      () => local.replace(userId: '   ', suppliers: const []),
      throwsA(isA<ArgumentError>()),
    );

    expect(await local.readSnapshot(userId: '   '), isEmpty);
  });

  test('remote supplier discovery rejects stale response after token switch', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    addTearDown(() => apiClient.client.dio.close(force: true));

    apiClient.client.dio.httpClientAdapter = _SwitchTokenAdapter(() async {
      apiClient.setAccessToken('token-b');
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{'data': <Object?>[]}),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    });

    apiClient.setAccessToken('token-a');
    final remote = SupplierDiscoveryRemoteDataSourceImpl(apiClient);

    await expectLater(
      () => remote.index(),
      throwsA(isA<StateError>()),
    );
  });
}

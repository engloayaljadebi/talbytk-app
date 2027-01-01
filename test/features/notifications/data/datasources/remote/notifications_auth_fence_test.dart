import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/notifications/data/datasources/local/notifications_local_datasource.dart';
import 'package:talbytk/features/notifications/data/datasources/remote/notifications_remote_datasource.dart';
import 'package:talbytk/features/notifications/data/repositories/notifications_repository_impl.dart';

class _AccountSwitchingAdapter implements HttpClientAdapter {
  _AccountSwitchingAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);
}

ResponseBody _pageBody({
  required String id,
  required int currentPage,
  required int lastPage,
}) {
  final payload = <String, Object?>{
    'data': <Map<String, Object?>>[
      <String, Object?>{
        'id': id,
        'type': 'order_response_received',
        'title': 'Title $id',
        'body': 'Body $id',
        'data': <String, Object?>{},
        'is_read': false,
        'read_at': null,
        'created_at': '2027-01-01T00:00:00.000Z',
        'updated_at': '2027-01-01T00:00:00.000Z',
      },
    ],
    'meta': <String, Object?>{
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': 100,
      'total': 2,
    },
  };

  return ResponseBody.fromString(
    jsonEncode(payload),
    200,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );
}

void main() {
  test('switching from account A to B during pagination aborts and never poisons drift cache A', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    addTearDown(() => apiClient.client.dio.close(force: true));

    var requestedPages = 0;
    apiClient.client.dio.httpClientAdapter = _AccountSwitchingAdapter((options) async {
      requestedPages++;
      // Simulate account switch right as page 1 resolves.
      apiClient.setAccessToken('token-b');
      return _pageBody(id: 'notif-page-1', currentPage: 1, lastPage: 2);
    });

    apiClient.setAccessToken('token-a');

    final repository = NotificationsRepositoryImpl(
      localDataSource: NotificationsLocalDatasourceImpl(db),
      remoteDataSource: NotificationsRemoteDatasourceImpl(apiClient),
    );

    await expectLater(
      () => repository.getNotifications(userId: 'user-a'),
      throwsA(isA<StateError>()),
    );

    expect(requestedPages, 1);
    expect(await db.select(db.notificationRecords).get(), isEmpty);
  });

  test('switching account during markRead rejects stale result', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    addTearDown(() => apiClient.client.dio.close(force: true));

    apiClient.client.dio.httpClientAdapter = _AccountSwitchingAdapter((options) async {
      apiClient.setAccessToken('token-b');
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{
          'data': <String, Object?>{
            'id': 'notif-1',
            'type': 'order_response_received',
            'title': 'T',
            'body': 'B',
            'data': <String, Object?>{},
            'is_read': true,
            'read_at': '2027-01-01T00:05:00.000Z',
            'created_at': '2027-01-01T00:00:00.000Z',
            'updated_at': '2027-01-01T00:05:00.000Z',
          },
        }),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    });

    apiClient.setAccessToken('token-a');
    final remote = NotificationsRemoteDatasourceImpl(apiClient);

    await expectLater(
      () => remote.markRead(notificationId: 'notif-1'),
      throwsA(isA<StateError>()),
    );
  });
}

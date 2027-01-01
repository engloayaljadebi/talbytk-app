import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/core/network/generated_api_client.dart';
import 'package:talbytk/features/notifications/data/datasources/local/notifications_local_datasource.dart';
import 'package:talbytk/features/notifications/data/datasources/remote/notifications_remote_datasource.dart';
import 'package:talbytk/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:talbytk/features/notifications/domain/usecases/notifications_usecase.dart';
import 'package:talbytk/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:talbytk/features/notifications/presentation/state/notifications_state.dart';

class _PagedAdapter implements HttpClientAdapter {
  _PagedAdapter(this.onFetch);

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

ResponseBody _jsonResponse(Map<String, Object?> payload) {
  return ResponseBody.fromString(
    jsonEncode(payload),
    200,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );
}

ResponseBody _page(
  int page,
  int lastPage, {
  List<String>? ids,
}) {
  final itemIds = ids ?? <String>['notif-$page'];
  return _jsonResponse(<String, Object?>{
    'data': <Map<String, Object?>>[
      for (final id in itemIds)
        <String, Object?>{
          'id': id,
          'type': 'order_response_received',
          'title': 'Title $id',
          'body': 'Body $id',
          'data': <String, Object?>{},
          'is_read': false,
          'read_at': null,
          'created_at':
              '2027-01-01T00:0${(10 - page).clamp(0, 9)}:00.000Z',
          'updated_at':
              '2027-01-01T00:0${(10 - page).clamp(0, 9)}:00.000Z',
        },
    ],
    'meta': <String, Object?>{
      'current_page': page,
      'last_page': lastPage,
      'per_page': 100,
      'total': lastPage,
    },
  });
}

ResponseBody _unreadCount(int count) {
  return _jsonResponse(<String, Object?>{
    'data': <String, Object?>{'unread_count': count},
  });
}

void main() {
  test(
    'getNotifications stops cleanly at maxPages even when lastPage is huge',
    () async {
      final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
      addTearDown(() => apiClient.client.dio.close(force: true));
      apiClient.setAccessToken('token-a');

      var requested = 0;
      apiClient.client.dio.httpClientAdapter = _PagedAdapter((options) async {
        requested++;
        return _page(requested, 999);
      });

      final remote = NotificationsRemoteDatasourceImpl(apiClient, maxPages: 3);
      final results = await remote.getNotifications();

      expect(requested, 3);
      expect(
        results.map((e) => e.id).toList(),
        <String>['notif-1', 'notif-2', 'notif-3'],
      );
    },
  );

  test('maxPages still enforces auth-revision fence on token switch', () async {
    final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
    addTearDown(() => apiClient.client.dio.close(force: true));
    apiClient.setAccessToken('token-a');

    apiClient.client.dio.httpClientAdapter = _PagedAdapter((options) async {
      apiClient.setAccessToken('token-b');
      return _page(1, 999);
    });

    final remote = NotificationsRemoteDatasourceImpl(apiClient, maxPages: 3);

    await expectLater(
      () => remote.getNotifications(),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'initial sync fetches pages 1..3 and loadMore resumes pages 4..5 without loss or duplicates',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
      addTearDown(() => apiClient.client.dio.close(force: true));
      apiClient.setAccessToken('token-a');

      final requestedPages = <int>[];
      apiClient.client.dio.httpClientAdapter = _PagedAdapter((options) async {
        if (options.path.endsWith('/unread-count')) {
          return _unreadCount(5);
        }
        final page = (options.queryParameters['page'] as num?)?.toInt() ?? 1;
        requestedPages.add(page);
        if (page == 4) {
          // Include duplicate id from page 3 with page 3's original timestamp
          // to verify deduplication on upsert without reordering.
          return _jsonResponse(<String, Object?>{
            'data': <Map<String, Object?>>[
              <String, Object?>{
                'id': 'notif-3',
                'type': 'order_response_received',
                'title': 'Title notif-3',
                'body': 'Body notif-3',
                'data': <String, Object?>{},
                'is_read': false,
                'read_at': null,
                'created_at': '2027-01-01T00:07:00.000Z',
                'updated_at': '2027-01-01T00:07:00.000Z',
              },
              <String, Object?>{
                'id': 'notif-4',
                'type': 'order_response_received',
                'title': 'Title notif-4',
                'body': 'Body notif-4',
                'data': <String, Object?>{},
                'is_read': false,
                'read_at': null,
                'created_at': '2027-01-01T00:06:00.000Z',
                'updated_at': '2027-01-01T00:06:00.000Z',
              },
            ],
            'meta': <String, Object?>{
              'current_page': 4,
              'last_page': 5,
              'per_page': 100,
              'total': 5,
            },
          });
        }
        return _page(page, 5);
      });

      final local = NotificationsLocalDatasourceImpl(database);
      final remote = NotificationsRemoteDatasourceImpl(apiClient, maxPages: 3);
      final repository = NotificationsRepositoryImpl(
        localDataSource: local,
        remoteDataSource: remote,
      );
      final controller = NotificationsController(
        NotificationsUseCase(repository),
        userId: 'user-a',
      );
      addTearDown(controller.dispose);

      // Seed another user's row to verify user isolation.
      await local.replaceNotifications(
        userId: 'user-b',
        notifications: (await remote.getNotificationsPage(startPage: 1))
            .notifications
            .take(1)
            .toList(),
      );
      requestedPages.clear();

      await controller.load();

      expect(requestedPages, <int>[1, 2, 3]);
      expect(controller.state.status, NotificationsLoadStatus.loaded);
      expect(controller.state.hasMorePages, isTrue);
      expect(controller.state.nextPage, 4);
      expect(controller.state.unreadCount, 5);
      expect(
        controller.state.notifications.map((e) => e.id).toList(),
        <String>['notif-1', 'notif-2', 'notif-3'],
      );

      await controller.loadMore();

      expect(requestedPages, <int>[1, 2, 3, 4, 5]);
      expect(controller.state.status, NotificationsLoadStatus.loaded);
      expect(controller.state.hasMorePages, isFalse);
      expect(controller.state.nextPage, isNull);
      expect(controller.state.isLoadingMore, isFalse);
      expect(
        controller.state.notifications.map((e) => e.id).toList(),
        <String>['notif-1', 'notif-2', 'notif-3', 'notif-4', 'notif-5'],
      );

      final userACached = await local.getNotifications(userId: 'user-a');
      final userBCached = await local.getNotifications(userId: 'user-b');
      expect(userACached.length, 5);
      expect(userBCached.map((e) => e.id).toList(), <String>['notif-1']);
    },
  );

  test(
    'overlapping loadMore calls only execute one page batch',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
      addTearDown(() => apiClient.client.dio.close(force: true));
      apiClient.setAccessToken('token-a');

      final page4Gate = Completer<void>();
      final requestedPages = <int>[];
      apiClient.client.dio.httpClientAdapter = _PagedAdapter((options) async {
        if (options.path.endsWith('/unread-count')) {
          return _unreadCount(4);
        }
        final page = (options.queryParameters['page'] as num?)?.toInt() ?? 1;
        requestedPages.add(page);
        if (page == 4) {
          await page4Gate.future;
        }
        return _page(page, 4);
      });

      final local = NotificationsLocalDatasourceImpl(database);
      final remote = NotificationsRemoteDatasourceImpl(apiClient, maxPages: 3);
      final repository = NotificationsRepositoryImpl(
        localDataSource: local,
        remoteDataSource: remote,
      );
      final controller = NotificationsController(
        NotificationsUseCase(repository),
        userId: 'user-a',
      );
      addTearDown(controller.dispose);

      await controller.load();
      expect(requestedPages, <int>[1, 2, 3]);

      final first = controller.loadMore();
      final second = controller.loadMore();
      page4Gate.complete();
      await Future.wait(<Future<void>>[first, second]);

      expect(requestedPages, <int>[1, 2, 3, 4]);
      expect(controller.state.hasMorePages, isFalse);
      expect(controller.state.notifications.length, 4);
    },
  );

  test(
    'token switch during loadMore aborts cleanly without writing stale pages to Drift',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final apiClient = GeneratedApiClient.create(baseUrl: 'http://localhost');
      addTearDown(() => apiClient.client.dio.close(force: true));
      apiClient.setAccessToken('token-a');

      apiClient.client.dio.httpClientAdapter = _PagedAdapter((options) async {
        if (options.path.endsWith('/unread-count')) {
          return _unreadCount(5);
        }
        final page = (options.queryParameters['page'] as num?)?.toInt() ?? 1;
        if (page == 4) {
          apiClient.setAccessToken('token-b');
        }
        return _page(page, 5);
      });

      final local = NotificationsLocalDatasourceImpl(database);
      final remote = NotificationsRemoteDatasourceImpl(apiClient, maxPages: 3);
      final repository = NotificationsRepositoryImpl(
        localDataSource: local,
        remoteDataSource: remote,
      );
      final controller = NotificationsController(
        NotificationsUseCase(repository),
        userId: 'user-a',
      );
      addTearDown(controller.dispose);

      await controller.load();
      expect(controller.state.hasMorePages, isTrue);
      expect(controller.state.nextPage, 4);

      await controller.loadMore();

      expect(controller.state.status, NotificationsLoadStatus.failure);
      final userACached = await local.getNotifications(userId: 'user-a');
      expect(
        userACached.map((e) => e.id).toList(),
        <String>['notif-1', 'notif-2', 'notif-3'],
      );
    },
  );
}

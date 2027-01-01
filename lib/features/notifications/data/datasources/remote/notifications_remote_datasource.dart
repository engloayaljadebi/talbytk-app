import 'package:flutter/foundation.dart';

import '../../../../../core/network/generated_api_client.dart';
import '../../mappers/notifications_mapper.dart';
import '../../models/notifications_model.dart';

typedef NotificationMarkAllReadResult = ({int updatedCount, int unreadCount});

typedef NotificationsPageResult = ({
  List<NotificationModel> notifications,
  bool hasMorePages,
  int? nextPage,
});

abstract class NotificationsRemoteDatasource {
  Future<List<NotificationModel>> getNotifications();

  Future<NotificationModel> markRead({required String notificationId});

  Future<NotificationMarkAllReadResult> markAllRead();

  Future<int> getUnreadCount();
}

class NotificationsRemoteDatasourceImpl
    implements NotificationsRemoteDatasource {
  NotificationsRemoteDatasourceImpl(
    this._apiClient, {
    this.maxPages = defaultMaxPages,
  }) : assert(maxPages >= 1, 'maxPages must be at least 1.');

  static const int _perPage = 100;
  static const int defaultMaxPages = 50;

  final GeneratedApiClient _apiClient;
  final int maxPages;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final result = await getNotificationsPage(startPage: 1);

    return result.notifications;
  }

  Future<NotificationsPageResult> getNotificationsPage({
    int startPage = 1,
  }) async {
    if (startPage < 1) {
      throw ArgumentError.value(startPage, 'startPage', 'Must be at least 1.');
    }

    final authExtra = _apiClient.captureProtectedRequestAuthExtra();
    final notificationsById = <String, NotificationModel>{};

    var page = startPage;
    var fetchedPages = 0;
    var hasMorePages = false;
    int? nextPage;

    while (true) {
      _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

      final response = await _apiClient.notifications.notificationIndex(
        page: page,
        perPage: _perPage,
        extra: authExtra,
      );

      _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

      final responseBody = response.data;

      if (responseBody == null) {
        throw StateError('Notifications response does not contain data.');
      }

      for (final resource in responseBody.data) {
        final notification = NotificationsMapper.fromResource(resource);

        notificationsById[notification.id] = notification;
      }

      fetchedPages += 1;

      if (page >= responseBody.meta.lastPage) {
        break;
      }

      if (fetchedPages >= maxPages) {
        hasMorePages = true;
        nextPage = page + 1;
        debugPrint(
          'Notifications sync stopped at maxPages=$maxPages '
          '(lastPage=${responseBody.meta.lastPage}, nextPage=$nextPage).',
        );
        break;
      }

      page += 1;
    }

    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

    return (
      notifications: List<NotificationModel>.unmodifiable(
        notificationsById.values,
      ),
      hasMorePages: hasMorePages,
      nextPage: nextPage,
    );
  }

  @override
  Future<NotificationModel> markRead({required String notificationId}) async {
    final authExtra = _apiClient.captureProtectedRequestAuthExtra();

    final response = await _apiClient.notifications.notificationMarkRead(
      notification: notificationId,
      extra: authExtra,
    );

    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

    final responseBody = response.data;

    if (responseBody == null) {
      throw StateError('Mark-read response does not contain data.');
    }

    final notification = NotificationsMapper.fromResource(responseBody.data);

    if (notification.id != notificationId) {
      throw const FormatException(
        'Mark-read response notification id does not match the request.',
      );
    }

    if (!notification.isRead || notification.readAt == null) {
      throw const FormatException(
        'Mark-read response does not contain a valid read state.',
      );
    }

    return notification;
  }

  @override
  Future<NotificationMarkAllReadResult> markAllRead() async {
    final authExtra = _apiClient.captureProtectedRequestAuthExtra();

    final response = await _apiClient.notifications.notificationMarkAllRead(
      extra: authExtra,
    );

    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

    final responseBody = response.data;

    if (responseBody == null) {
      throw StateError('Mark-all-read response does not contain data.');
    }

    return (
      updatedCount: responseBody.data.updatedCount,
      unreadCount: responseBody.data.unreadCount,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final authExtra = _apiClient.captureProtectedRequestAuthExtra();

    final response = await _apiClient.notifications.notificationUnreadCount(
      extra: authExtra,
    );

    _apiClient.ensureProtectedRequestAuthCurrent(authExtra);

    final responseBody = response.data;

    if (responseBody == null) {
      throw StateError('Unread-count response does not contain data.');
    }

    return responseBody.data.unreadCount;
  }
}

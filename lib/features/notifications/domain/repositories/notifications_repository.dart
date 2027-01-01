import '../entities/notifications_entity.dart';

typedef NotificationsSyncPage = ({
  List<NotificationsEntity> notifications,
  bool hasMorePages,
  int? nextPage,
});

abstract class NotificationsRepository {
  Future<List<NotificationsEntity>> getNotifications({required String userId});

  Future<NotificationsEntity> markRead({
    required String userId,
    required String notificationId,
  });

  Future<int> markAllRead({required String userId});

  Future<int> getUnreadCount({required String userId});
}

abstract class PaginatedNotificationsRepository
    implements NotificationsRepository {
  Future<NotificationsSyncPage> getNotificationsPage({
    required String userId,
    int startPage = 1,
  });
}

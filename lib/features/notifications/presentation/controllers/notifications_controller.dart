import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/notifications_entity.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../../domain/usecases/notifications_usecase.dart';
import '../state/notifications_state.dart';

final class NotificationsController extends ChangeNotifier {
  NotificationsController(
    this._useCase, {
    required this.userId,
    bool autoLoad = false,
  }) {
    if (autoLoad) {
      load();
    }
  }

  final NotificationsUseCase _useCase;

  final String userId;

  NotificationsState state = const NotificationsState();

  int _stateGeneration = 0;
  bool _disposed = false;

  Future<void> load() async {
    if (state.isLoading || state.isLoadingMore || state.isMutating || _disposed) {
      return;
    }

    final generation = ++_stateGeneration;

    _setState(
      state.copyWith(
        status: NotificationsLoadStatus.loading,
        clearErrorMessage: true,
      ),
    );

    late final NotificationsSyncPage page;

    try {
      page = await _useCase.fetchPage(userId: userId, startPage: 1);
    } catch (error, stackTrace) {
      debugPrint(
        'Notifications loading failed: '
        '$error\n$stackTrace',
      );

      if (_disposed || generation != _stateGeneration) {
        return;
      }

      _setState(
        NotificationsState(
          status: NotificationsLoadStatus.failure,
          errorMessage: _messageForError(
            error,
            fallback: 'تعذر تحميل الإشعارات. حاول مرة أخرى.',
          ),
        ),
      );

      return;
    }

    if (_disposed || generation != _stateGeneration) {
      return;
    }

    final notifications = page.notifications;
    var unreadCount = notifications.where((n) => !n.isRead).length;
    String? countWarning;

    try {
      unreadCount = await _useCase.getUnreadCount(userId: userId);
    } catch (error, stackTrace) {
      debugPrint(
        'Notifications unread-count loading failed: '
        '$error\n$stackTrace',
      );

      if (_disposed || generation != _stateGeneration) {
        return;
      }

      final statusCode = _httpStatusCode(error);
      if (statusCode == 401 || statusCode == 403 || error is StateError) {
        _setState(
          NotificationsState(
            status: NotificationsLoadStatus.failure,
            errorMessage: _messageForError(
              error,
              fallback: 'تعذر تحميل الإشعارات. حاول مرة أخرى.',
            ),
          ),
        );

        return;
      }

      countWarning = 'تم تحميل الإشعارات، لكن تعذر تحديث العدد الآن.';
    }

    if (_disposed || generation != _stateGeneration) {
      return;
    }

    _setState(
      NotificationsState(
        status: NotificationsLoadStatus.loaded,
        notifications: List<NotificationsEntity>.unmodifiable(notifications),
        unreadCount: unreadCount,
        hasMorePages: page.hasMorePages,
        nextPage: page.nextPage,
        errorMessage: countWarning,
      ),
    );
  }

  Future<void> loadMore() async {
    final targetPage = state.nextPage;
    if (_disposed ||
        state.isLoading ||
        state.isLoadingMore ||
        state.isMutating ||
        !state.hasMorePages ||
        targetPage == null) {
      return;
    }

    final generation = ++_stateGeneration;
    final snapshot = state;

    _setState(
      state.copyWith(isLoadingMore: true, clearErrorMessage: true),
    );

    late final NotificationsSyncPage page;

    try {
      page = await _useCase.fetchPage(userId: userId, startPage: targetPage);
    } catch (error, stackTrace) {
      debugPrint(
        'Notifications load-more failed: '
        '$error\n$stackTrace',
      );

      if (_disposed || generation != _stateGeneration) {
        return;
      }

      final statusCode = _httpStatusCode(error);
      if (statusCode == 401 || statusCode == 403 || error is StateError) {
        _setState(
          NotificationsState(
            status: NotificationsLoadStatus.failure,
            errorMessage: _messageForError(
              error,
              fallback: 'تعذر تحميل المزيد من الإشعارات. حاول مرة أخرى.',
            ),
          ),
        );

        return;
      }

      _setState(
        snapshot.copyWith(
          isLoadingMore: false,
          errorMessage: _messageForError(
            error,
            fallback: 'تعذر تحميل المزيد من الإشعارات. حاول مرة أخرى.',
          ),
        ),
      );

      return;
    }

    if (_disposed || generation != _stateGeneration) {
      return;
    }

    _setState(
      snapshot.copyWith(
        status: NotificationsLoadStatus.loaded,
        notifications: List<NotificationsEntity>.unmodifiable(page.notifications),
        hasMorePages: page.hasMorePages,
        nextPage: page.nextPage,
        clearNextPage: page.nextPage == null,
        isLoadingMore: false,
        clearErrorMessage: true,
      ),
    );
  }

  Future<bool> markRead(String notificationId) async {
    if (_disposed ||
        notificationId.trim().isEmpty ||
        state.isLoadingMore ||
        state.isMarkingAllRead ||
        state.markingReadNotificationId != null) {
      return false;
    }

    final mutationGeneration = ++_stateGeneration;
    final snapshot = state;

    _setState(
      state.copyWith(
        markingReadNotificationId: notificationId,
        clearErrorMessage: true,
      ),
    );

    late final NotificationsEntity updated;

    try {
      updated = await _useCase.markRead(
        userId: userId,
        notificationId: notificationId,
      );
    } catch (error, stackTrace) {
      debugPrint(
        'Notification mark-read mutation failed: '
        '$error\n$stackTrace',
      );

      if (_disposed || mutationGeneration != _stateGeneration) {
        return false;
      }

      _setState(
        snapshot.copyWith(
          errorMessage: _messageForError(
            error,
            fallback: 'تعذر تحديث حالة الإشعار. حاول مرة أخرى.',
            notFoundMessage: 'الإشعار غير موجود أو تم حذفه.',
          ),
          clearMarkingReadNotificationId: true,
        ),
      );

      return false;
    }

    if (_disposed || mutationGeneration != _stateGeneration) {
      return true;
    }

    final baseNotifications = state.notifications.isNotEmpty
        ? state.notifications
        : snapshot.notifications;

    final wasUnread = baseNotifications.any(
      (notification) => notification.id == updated.id && !notification.isRead,
    );

    final committedUnreadCount = wasUnread && snapshot.unreadCount > 0
        ? snapshot.unreadCount - 1
        : snapshot.unreadCount;

    final committedNotifications = <NotificationsEntity>[
      for (final notification in baseNotifications)
        if (notification.id == updated.id) updated else notification,
    ];

    var unreadCount = committedUnreadCount;

    String? refreshWarning;

    try {
      unreadCount = await _useCase.getUnreadCount(userId: userId);
    } catch (error, stackTrace) {
      debugPrint(
        'Notification unread-count refresh failed '
        'after committed mark-read: '
        '$error\n$stackTrace',
      );

      refreshWarning = 'تم تحديث الإشعار، لكن تعذر تحديث العدد الآن.';
    }

    if (_disposed || mutationGeneration != _stateGeneration) {
      return true;
    }

    _setState(
      state.copyWith(
        status: NotificationsLoadStatus.loaded,
        notifications: committedNotifications,
        unreadCount: unreadCount,
        clearMarkingReadNotificationId: true,
        errorMessage: refreshWarning,
        clearErrorMessage: refreshWarning == null,
      ),
    );

    return true;
  }

  Future<bool> markAllRead() async {
    if (_disposed ||
        state.isLoadingMore ||
        state.isMarkingAllRead ||
        state.markingReadNotificationId != null) {
      return false;
    }

    final mutationGeneration = ++_stateGeneration;
    final snapshot = state;

    _setState(state.copyWith(isMarkingAllRead: true, clearErrorMessage: true));

    late final int unreadCount;

    try {
      unreadCount = await _useCase.markAllRead(userId: userId);
    } catch (error, stackTrace) {
      debugPrint(
        'Notifications mark-all-read mutation failed: '
        '$error\n$stackTrace',
      );

      if (_disposed || mutationGeneration != _stateGeneration) {
        return false;
      }

      _setState(
        snapshot.copyWith(
          isMarkingAllRead: false,
          errorMessage: _messageForError(
            error,
            fallback: 'تعذر تعليم جميع الإشعارات كمقروءة.',
          ),
        ),
      );

      return false;
    }

    if (_disposed || mutationGeneration != _stateGeneration) {
      return true;
    }

    final committedReadAt = DateTime.now().toUtc();

    final committedNotifications = <NotificationsEntity>[
      for (final notification in snapshot.notifications)
        _asRead(notification, committedReadAt),
    ];

    var notifications = committedNotifications;

    String? refreshWarning;

    try {
      notifications = await _useCase(userId: userId);
    } catch (error, stackTrace) {
      debugPrint(
        'Notifications timeline refresh failed '
        'after committed mark-all-read: '
        '$error\n$stackTrace',
      );

      refreshWarning =
          'تم تعليم الإشعارات كمقروءة، لكن تعذر تحديث القائمة الآن.';
    }

    if (_disposed || mutationGeneration != _stateGeneration) {
      return true;
    }

    _setState(
      NotificationsState(
        status: NotificationsLoadStatus.loaded,
        notifications: List<NotificationsEntity>.unmodifiable(notifications),
        unreadCount: unreadCount,
        hasMorePages: snapshot.hasMorePages,
        nextPage: snapshot.nextPage,
        errorMessage: refreshWarning,
      ),
    );

    return true;
  }

  NotificationsEntity _asRead(
    NotificationsEntity notification,
    DateTime readAt,
  ) {
    if (notification.isRead) {
      return notification;
    }

    return NotificationsEntity(
      id: notification.id,
      type: notification.type,
      title: notification.title,
      body: notification.body,
      data: notification.data,
      isRead: true,
      readAt: readAt,
      createdAt: notification.createdAt,
      updatedAt: readAt,
    );
  }

  int? _httpStatusCode(Object error) {
    if (error is DioException) {
      return error.response?.statusCode;
    }

    return null;
  }

  String _messageForError(
    Object error, {
    required String fallback,
    String? notFoundMessage,
  }) {
    final statusCode = _httpStatusCode(error);

    return switch (statusCode) {
      401 => 'انتهت جلستك. سجّل الدخول للمتابعة.',
      403 => 'ليس لديك صلاحية للوصول إلى الإشعارات.',
      404 => notFoundMessage ?? 'المورد المطلوب غير موجود.',
      _ => fallback,
    };
  }

  void _setState(NotificationsState value) {
    if (_disposed) {
      return;
    }

    state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/notifications/domain/entities/notifications_entity.dart';
import 'package:talbytk/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:talbytk/features/notifications/domain/usecases/notifications_usecase.dart';
import 'package:talbytk/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:talbytk/features/notifications/presentation/state/notifications_state.dart';

DioException _httpError(int statusCode, String path) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    response: Response<Object?>(requestOptions: options, statusCode: statusCode),
    type: DioExceptionType.badResponse,
  );
}

NotificationsEntity _item({required String id, required bool isRead}) {
  final now = DateTime.utc(2027, 1, 1);
  return NotificationsEntity(
    id: id,
    type: 'order_response_received',
    title: 'Title $id',
    body: 'Body $id',
    data: const <String, Object?>{},
    isRead: isRead,
    readAt: isRead ? now : null,
    createdAt: now,
    updatedAt: now,
  );
}

class _ConfigurableRepository implements NotificationsRepository {
  Object? getNotificationsError;
  Object? getUnreadCountError;
  Object? markReadError;
  List<NotificationsEntity> items = <NotificationsEntity>[
    _item(id: 'n1', isRead: false),
    _item(id: 'n2', isRead: true),
  ];

  @override
  Future<List<NotificationsEntity>> getNotifications({required String userId}) async {
    if (getNotificationsError != null) {
      throw getNotificationsError!;
    }
    return items;
  }

  @override
  Future<int> getUnreadCount({required String userId}) async {
    if (getUnreadCountError != null) {
      throw getUnreadCountError!;
    }
    return items.where((n) => !n.isRead).length;
  }

  @override
  Future<int> markAllRead({required String userId}) async => 0;

  @override
  Future<NotificationsEntity> markRead({
    required String userId,
    required String notificationId,
  }) async {
    if (markReadError != null) {
      throw markReadError!;
    }
    return _item(id: notificationId, isRead: true);
  }
}

void main() {
  test('distinguishes 401 and 403 error messages on load', () async {
    final repo = _ConfigurableRepository();
    final controller = NotificationsController(
      NotificationsUseCase(repo),
      userId: 'user-a',
    );

    repo.getNotificationsError = _httpError(401, '/notifications');
    await controller.load();
    expect(controller.state.status, NotificationsLoadStatus.failure);
    expect(controller.state.errorMessage, 'انتهت جلستك. سجّل الدخول للمتابعة.');

    repo.getNotificationsError = _httpError(403, '/notifications');
    await controller.load();
    expect(controller.state.status, NotificationsLoadStatus.failure);
    expect(controller.state.errorMessage, 'ليس لديك صلاحية للوصول إلى الإشعارات.');
  });

  test('distinguishes 404 error message on markRead', () async {
    final repo = _ConfigurableRepository();
    final controller = NotificationsController(
      NotificationsUseCase(repo),
      userId: 'user-a',
    );

    await controller.load();
    repo.markReadError = _httpError(404, '/notifications/n1/read');

    final result = await controller.markRead('n1');
    expect(result, isFalse);
    expect(controller.state.errorMessage, 'الإشعار غير موجود أو تم حذفه.');
  });

  test('partial failure in getUnreadCount preserves loaded notifications list', () async {
    final repo = _ConfigurableRepository();
    final controller = NotificationsController(
      NotificationsUseCase(repo),
      userId: 'user-a',
    );

    repo.getUnreadCountError = _httpError(500, '/notifications/unread-count');
    await controller.load();

    expect(controller.state.status, NotificationsLoadStatus.loaded);
    expect(controller.state.notifications, hasLength(2));
    expect(controller.state.unreadCount, 1);
    expect(
      controller.state.errorMessage,
      'تم تحميل الإشعارات، لكن تعذر تحديث العدد الآن.',
    );
  });

  test('401 during getUnreadCount does not mask session expiry behind loaded state', () async {
    final repo = _ConfigurableRepository();
    final controller = NotificationsController(
      NotificationsUseCase(repo),
      userId: 'user-a',
    );

    repo.getUnreadCountError = _httpError(401, '/notifications/unread-count');
    await controller.load();

    expect(controller.state.status, NotificationsLoadStatus.failure);
    expect(controller.state.errorMessage, 'انتهت جلستك. سجّل الدخول للمتابعة.');
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/notifications/domain/entities/notifications_entity.dart';
import 'package:talbytk/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:talbytk/features/notifications/domain/usecases/notifications_usecase.dart';
import 'package:talbytk/features/notifications/presentation/controllers/notifications_controller.dart';

NotificationsEntity _entity({required String id, required bool isRead}) {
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

class _ControllableRepository implements NotificationsRepository {
  Completer<List<NotificationsEntity>>? loadCompleter;
  List<NotificationsEntity> latestList = <NotificationsEntity>[
    _entity(id: 'n1', isRead: false),
  ];
  int latestUnread = 1;

  @override
  Future<List<NotificationsEntity>> getNotifications({required String userId}) {
    final completer = loadCompleter;
    if (completer != null) {
      loadCompleter = null;
      return completer.future;
    }
    return Future<List<NotificationsEntity>>.value(latestList);
  }

  @override
  Future<int> getUnreadCount({required String userId}) =>
      Future<int>.value(latestUnread);

  @override
  Future<int> markAllRead({required String userId}) async {
    latestList = <NotificationsEntity>[_entity(id: 'n1', isRead: true)];
    latestUnread = 0;
    return 0;
  }

  @override
  Future<NotificationsEntity> markRead({
    required String userId,
    required String notificationId,
  }) async {
    final updated = _entity(id: notificationId, isRead: true);
    latestList = <NotificationsEntity>[updated];
    latestUnread = 0;
    return updated;
  }
}

void main() {
  test('stale load completing after markRead does not revert read state', () async {
    final repo = _ControllableRepository();
    final controller = NotificationsController(
      NotificationsUseCase(repo),
      userId: 'user-a',
    );

    await controller.load();
    expect(controller.state.notifications.single.isRead, isFalse);

    final staleLoad = Completer<List<NotificationsEntity>>();
    repo.loadCompleter = staleLoad;
    final loadFuture = controller.load();

    final markFuture = controller.markRead('n1');
    await markFuture;

    staleLoad.complete(<NotificationsEntity>[_entity(id: 'n1', isRead: false)]);
    await loadFuture;

    expect(controller.state.notifications.single.isRead, isTrue);
    expect(controller.state.unreadCount, 0);
  });

  test('stale load completing after markAllRead does not revert read state', () async {
    final repo = _ControllableRepository();
    final controller = NotificationsController(
      NotificationsUseCase(repo),
      userId: 'user-a',
    );

    await controller.load();
    expect(controller.state.unreadCount, 1);

    final staleLoad = Completer<List<NotificationsEntity>>();
    repo.loadCompleter = staleLoad;
    final loadFuture = controller.load();

    await controller.markAllRead();

    staleLoad.complete(<NotificationsEntity>[_entity(id: 'n1', isRead: false)]);
    await loadFuture;

    expect(controller.state.notifications.single.isRead, isTrue);
    expect(controller.state.unreadCount, 0);
  });
}

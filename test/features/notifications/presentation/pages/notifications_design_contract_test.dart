import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/features/notifications/domain/entities/notifications_entity.dart';
import 'package:talbytk/features/notifications/presentation/state/notifications_state.dart';
import 'package:talbytk/features/notifications/presentation/widgets/notifications_widget.dart';

void main() {
  testWidgets(
    'notification cards use shared borderless surfaces and preserve mark-read action',
    (tester) async {
      String? markedId;
      final notification = NotificationsEntity(
        id: 'notification-1',
        type: 'order_response_received',
        title: 'تم تحديث طلبك',
        body: 'وصل رد جديد على الطلب',
        data: const <String, dynamic>{'order_id': 'order-1'},
        isRead: false,
        readAt: null,
        createdAt: DateTime.utc(2026, 11, 27, 1),
        updatedAt: DateTime.utc(2026, 11, 27, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NotificationsWidget(
              state: NotificationsState(
                status: NotificationsLoadStatus.loaded,
                notifications: [notification],
                unreadCount: 1,
              ),
              onRetry: () async {},
              onRefresh: () async {},
              onMarkRead: (id) async {
                markedId = id;
                return true;
              },
            ),
          ),
        ),
      );

      expect(find.byType(AppCard), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('notification-unread-notification-1'),
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('notification-tile-notification-1')),
      );
      await tester.pump();

      expect(markedId, 'notification-1');
    },
  );
}

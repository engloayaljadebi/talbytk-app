import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notifications_provider.dart';
import '../widgets/notifications_widget.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

final class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      unawaited(ref.read(notificationsProvider(widget.userId)).load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(notificationsProvider(widget.userId));
    final state = controller.state;
    final colors = Theme.of(context).colorScheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          backgroundColor: colors.surface,
          surfaceTintColor: colors.surface,
          foregroundColor: colors.onSurface,
          title: Text(
            'الإشعارات',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: AppFontWeights.bold),
          ),
          actions: [
            if (state.hasUnread)
              IconButton(
                tooltip: 'تحديد الكل كمقروء',
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                key: const ValueKey<String>('notifications-mark-all-read'),
                onPressed: state.isMutating
                    ? null
                    : () async {
                        await controller.markAllRead();
                      },
                icon: const Icon(Icons.done_all_rounded),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: NotificationsWidget(
            state: state,
            onRetry: controller.load,
            onRefresh: controller.load,
            onMarkRead: controller.markRead,
          ),
        ),
      ),
    );
  }
}

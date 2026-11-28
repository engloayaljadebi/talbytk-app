import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Shared dialog surface that inherits shape, elevation and colors from theme.
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.content,
    super.key,
    this.title,
    this.actions = const [],
    this.scrollable = true,
  });

  final Widget content;
  final Widget? title;
  final List<Widget> actions;
  final bool scrollable;

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    bool useRootNavigator = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: title,
      content: content,
      actions: actions,
      scrollable: scrollable,
      titlePadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
    );
  }
}

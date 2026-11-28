import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';

/// Shared empty-state presentation for lists and feature pages.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    this.message,
    super.key,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.actionVariant = AppButtonVariant.secondary,
    this.maxWidth = 360,
  }) : assert(
         actionLabel == null || onAction != null,
         'onAction is required when actionLabel is provided.',
       );

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppButtonVariant actionVariant;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.hasBoundedHeight && constraints.maxHeight < 320;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SingleChildScrollView(
              primary: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: isCompact ? AppSpacing.sm : AppSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: SizedBox.square(
                        dimension: isCompact ? 64 : 72,
                        child: Icon(
                          icon,
                          size: isCompact ? 30 : 34,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    SizedBox(height: isCompact ? AppSpacing.md : AppSpacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium,
                    ),
                    if (message != null && message!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        message!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (actionLabel != null) ...[
                      SizedBox(
                        height: isCompact ? AppSpacing.md : AppSpacing.xl,
                      ),
                      AppButton(
                        label: actionLabel!,
                        onPressed: onAction,
                        variant: actionVariant,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

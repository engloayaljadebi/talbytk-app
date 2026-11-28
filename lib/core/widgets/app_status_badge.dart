import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Semantic color roles for compact status labels.
enum AppStatusTone { primary, success, warning, error, info, neutral }

/// Borderless status pill with a low-contrast tonal background.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    required this.label,
    super.key,
    this.tone = AppStatusTone.neutral,
    this.icon,
    this.foregroundColor,
    this.backgroundColor,
    this.compact = false,
  });

  final String label;
  final AppStatusTone tone;
  final IconData? icon;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool compact;

  Color _toneColor(ColorScheme colors) => switch (tone) {
    AppStatusTone.primary => colors.primary,
    AppStatusTone.success => AppColors.success,
    AppStatusTone.warning => AppColors.warning,
    AppStatusTone.error => colors.error,
    AppStatusTone.info => AppColors.info,
    AppStatusTone.neutral => colors.onSurfaceVariant,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = foregroundColor ?? _toneColor(colors);
    final background = backgroundColor ?? foreground.withValues(alpha: 0.11);
    final verticalPadding = compact ? AppSpacing.xs : AppSpacing.sm;
    final horizontalPadding = compact ? AppSpacing.sm : AppSpacing.md;

    return Semantics(
      label: label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 13 : 15, color: foreground),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

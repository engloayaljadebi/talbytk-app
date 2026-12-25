import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';

/// Shared soft elevated rounded-square icon badge backed strictly by the
/// global theme tokens in `lib/core/theme/`.
///
/// Change [AppColors.primary], [AppColors.iconBadgeBackground],
/// [AppShadows.iconBadge], [AppRadius.iconBadge], or [AppIcons.badgeSize] to
/// update icon badges across the entire application.
class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    this.size = AppIcons.badgeSize,
    this.iconSize = AppIcons.badgeIcon,
    this.iconColor,
    this.radius = AppRadius.iconBadge,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? Theme.of(context).colorScheme.surfaceContainerHigh
        : AppColors.iconBadgeBackground;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : AppColors.highlightWhite,
        ),
        boxShadow: isDark ? const [] : AppShadows.iconBadge,
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? AppColors.primary,
      ),
    );
  }
}

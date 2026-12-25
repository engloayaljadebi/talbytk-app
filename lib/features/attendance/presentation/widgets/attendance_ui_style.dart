import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_icons.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/widgets/app_icon_badge.dart';

/// Shared attendance UI helpers backed strictly by the global theme tokens in
/// `lib/core/theme/`. Updating [AppColors], [AppIcons], [AppRadius], or
/// [AppShadows] automatically updates both the whole app and these widgets.
abstract final class AttendanceUi {
  static const Color accentRed = AppColors.primary;
  static const Color accentRedSoft = AppColors.primaryLight;

  static Color canvas(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? theme.colorScheme.surface
        : AppColors.background;
  }

  static Color surface(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? theme.colorScheme.surfaceContainerHigh
        : AppColors.surface;
  }

  static Color fieldFill(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? theme.colorScheme.surfaceContainerHighest
        : AppColors.inputBackground;
  }

  static Color textPrimary(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? theme.colorScheme.onSurface
        : AppColors.textPrimary;
  }

  static Color textSecondary(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? theme.colorScheme.onSurfaceVariant
        : AppColors.textSecondary;
  }

  static Color divider(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? theme.colorScheme.outlineVariant.withValues(alpha: 0.4)
        : AppColors.divider;
  }

  static List<BoxShadow> cardShadow(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.dark) return const [];
    return AppShadows.card;
  }

  static List<BoxShadow> badgeShadow(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.dark) return const [];
    return AppShadows.iconBadge;
  }

  static List<BoxShadow> primaryGlow() => AppShadows.primaryGlow;

  static InputDecoration fieldDecoration(
    BuildContext context, {
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
  }) {
    final fill = fieldFill(context);
    final secondary = textSecondary(context);
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      hintStyle: TextStyle(color: secondary, fontSize: AppFontSizes.smallPlus),
      labelStyle: TextStyle(color: secondary, fontSize: AppFontSizes.small),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primary,
        fontSize: AppFontSizes.small,
        fontWeight: AppFontWeights.semiBold,
      ),
      filled: true,
      fillColor: fill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, color: AppColors.primary, size: AppIcons.medium),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }
}

/// Signature soft elevated rounded-square icon container with a crisp red icon.
class AttendanceIconBadge extends StatelessWidget {
  const AttendanceIconBadge({
    super.key,
    required this.icon,
    this.size = AppIcons.badgeSize,
    this.iconSize = AppIcons.badgeIcon,
    this.iconColor = AttendanceUi.accentRed,
    this.radius = AppRadius.iconBadge,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color iconColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AppIconBadge(
      icon: icon,
      size: size,
      iconSize: iconSize,
      iconColor: iconColor,
      radius: radius,
    );
  }
}

/// Soft elevated rounded container matching the reference card style.
class AttendanceElevatedCard extends StatelessWidget {
  const AttendanceElevatedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AttendanceUi.surface(context),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.85),
        ),
        boxShadow: AttendanceUi.cardShadow(context),
      ),
      child: child,
    );
  }
}

/// Clean section header with shadowed red icon badge + bold compact title.
class AttendanceSectionHeader extends StatelessWidget {
  const AttendanceSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AttendanceIconBadge(icon: icon, size: 42, iconSize: 20, radius: 13),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.bodyMedium,
                  fontWeight: AppFontWeights.bold,
                  color: AttendanceUi.textPrimary(context),
                ),
              ),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFontSizes.captionCompact,
                      color: AttendanceUi.textSecondary(context),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

/// Vibrant red glowing primary action button.
class AttendancePrimaryButton extends StatelessWidget {
  const AttendancePrimaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.height = 50,
    this.compact = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AttendanceUi.accentRed,
        disabledBackgroundColor: AttendanceUi.fieldFill(context),
        foregroundColor: Colors.white,
        disabledForegroundColor: AttendanceUi.textSecondary(context),
        elevation: 0,
        minimumSize: Size(compact ? 0 : double.infinity, compact ? 38 : height),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 20,
          vertical: compact ? 0 : 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(compact ? 12 : 16),
        ),
        textStyle: TextStyle(
          fontSize: compact ? 12.5 : 15,
          fontWeight: AppFontWeights.bold,
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 16 : 19),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (!enabled) return button;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        boxShadow: AttendanceUi.primaryGlow(),
      ),
      child: button,
    );
  }
}

/// Soft elevated neutral button (secondary actions like Previous / Check-out).
class AttendanceSoftButton extends StatelessWidget {
  const AttendanceSoftButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.height = 50,
    this.iconColor = AttendanceUi.accentRed,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final double height;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: enabled ? AttendanceUi.badgeShadow(context) : const [],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AttendanceUi.fieldFill(context),
          disabledBackgroundColor:
              AttendanceUi.fieldFill(context).withValues(alpha: 0.6),
          foregroundColor: AttendanceUi.textPrimary(context),
          disabledForegroundColor: AttendanceUi.textSecondary(context),
          elevation: 0,
          minimumSize: Size(double.infinity, height),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: TextStyle(
            fontSize: AppFontSizes.bodyCompact,
            fontWeight: AppFontWeights.semiBold,
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: enabled ? iconColor : AttendanceUi.textSecondary(context),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact pill chip for status / last-sync metadata.
class AttendanceStatusPill extends StatelessWidget {
  const AttendanceStatusPill({
    super.key,
    required this.icon,
    required this.label,
    this.color = AttendanceUi.accentRed,
    this.isAlert = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isAlert
            ? AttendanceUi.accentRedSoft
            : AttendanceUi.surface(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAlert
              ? AttendanceUi.accentRed.withValues(alpha: 0.25)
              : AttendanceUi.divider(context),
        ),
        boxShadow: isAlert ? const [] : AttendanceUi.badgeShadow(context),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFontSizes.captionCompact,
                fontWeight: AppFontWeights.semiBold,
                color: isAlert
                    ? AttendanceUi.accentRed
                    : AttendanceUi.textPrimary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

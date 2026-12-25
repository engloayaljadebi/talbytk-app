import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Visual variants supported by the shared Talbytk button.
enum AppButtonVariant { primary, secondary, destructive, text }

enum AppButtonSize { compact, regular, large }

/// Shared action button. It delegates colors and typography to ThemeData.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final String? loadingLabel;
  final bool isExpanded;

  double get _height => switch (size) {
    AppButtonSize.compact => 36,
    AppButtonSize.regular => 42,
    AppButtonSize.large => 46,
  };

  double get _horizontalPadding => switch (size) {
    AppButtonSize.compact => AppSpacing.sm,
    AppButtonSize.regular => AppSpacing.md,
    AppButtonSize.large => AppSpacing.lg,
  };

  Widget _buildChild(Color foreground) {
    if (isLoading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 19,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: foreground,
              semanticsLabel: loadingLabel ?? 'جارٍ التنفيذ',
            ),
          ),
          if (loadingLabel != null && loadingLabel!.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Text(loadingLabel!, textAlign: TextAlign.center)),
          ],
        ],
      );
    }

    final children = <Widget>[];
    if (leadingIcon != null) {
      children.add(Icon(leadingIcon, size: AppIcons.medium));
      children.add(const SizedBox(width: AppSpacing.xs));
    }
    children.add(Flexible(child: Text(label, textAlign: TextAlign.center)));
    if (trailingIcon != null) {
      children.add(const SizedBox(width: AppSpacing.xs));
      children.add(Icon(trailingIcon, size: AppIcons.medium));
    }

    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isEnabled = onPressed != null && !isLoading;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    );

    final Widget button;
    if (variant == AppButtonVariant.text) {
      button = TextButton(
        onPressed: isEnabled ? onPressed : null,
        style: TextButton.styleFrom(
          minimumSize: Size(0, _height),
          padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
          shape: shape,
        ),
        child: _buildChild(colors.primary),
      );
    } else {
      final backgroundColor = switch (variant) {
        AppButtonVariant.primary => colors.primary,
        AppButtonVariant.secondary => colors.primaryContainer,
        AppButtonVariant.destructive => colors.error,
        AppButtonVariant.text => colors.primary,
      };
      final foregroundColor = switch (variant) {
        AppButtonVariant.primary => colors.onPrimary,
        AppButtonVariant.secondary => colors.onPrimaryContainer,
        AppButtonVariant.destructive => colors.onError,
        AppButtonVariant.text => colors.primary,
      };

      button = FilledButton(
        onPressed: isEnabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          disabledBackgroundColor: colors.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: colors.onSurface.withValues(alpha: 0.38),
          elevation: 0,
          minimumSize: Size(0, _height),
          padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
          shape: shape,
        ),
        child: _buildChild(foregroundColor),
      );
    }

    if (!isExpanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

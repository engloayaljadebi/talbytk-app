import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';

Color ordersCanvasColor(ColorScheme colors) =>
    colors.brightness == Brightness.dark
    ? colors.surfaceContainer
    : AppColors.surface;

class OrderCardSurface extends StatelessWidget {
  const OrderCardSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.card);
    final background = isDark
        ? colors.surfaceContainerHigh
        : AppColors.surfaceElevated;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
        boxShadow: isDark ? null : AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

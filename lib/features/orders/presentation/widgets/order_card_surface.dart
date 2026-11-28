import 'package:flutter/material.dart';

import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';

Color ordersCanvasColor(ColorScheme colors) => colors.surfaceContainer;

class OrderCardSurface extends StatelessWidget {
  const OrderCardSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.card);
    final base = isDark ? colors.surfaceContainerHigh : colors.surface;
    final tint = Color.lerp(base, colors.primary, isDark ? 0.12 : 0.055)!;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [base, base, tint],
              stops: const [0, 0.35, 1],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

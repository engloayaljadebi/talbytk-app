import 'package:flutter/material.dart';

/// Shared base tint and brightness filters used by skeleton placeholders.
abstract final class SkeletonColors {
  static const double baseTintOpacity = 0.08;
  static const Color shimmerLowlightFilter = Color(0xFFF7F7F7);
  static const Color shimmerHighlightFilter = Color(0xFFFFFFFF);
  static const List<Color> shimmerFilterColors = [
    shimmerLowlightFilter,
    shimmerHighlightFilter,
    shimmerLowlightFilter,
  ];
  static const List<double> shimmerStops = [0.2, 0.5, 0.8];

  static Color baseColor(ColorScheme colorScheme, {Color? override}) {
    return override ??
        Color.alphaBlend(
          colorScheme.onSurface.withValues(alpha: baseTintOpacity),
          colorScheme.surface,
        );
  }
}

import 'package:flutter/material.dart';

import '../../theme/app_radius.dart';
import 'skeleton_colors.dart';

/// A theme-aware shape primitive used to compose loading placeholders.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.color,
  });

  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;

  /// Optional base color. Group shimmer modulates brightness without replacing
  /// this color's hue.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fillColor = SkeletonColors.baseColor(
      Theme.of(context).colorScheme,
      override: color,
    );

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}

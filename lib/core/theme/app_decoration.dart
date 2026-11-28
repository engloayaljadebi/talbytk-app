import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_shadows.dart';

/// Reusable surface decorations. Prefer these over local BoxDecoration values
/// when the visual role is shared across screens.
class AppDecoration {
  AppDecoration._();

  static const BoxDecoration card = BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
    boxShadow: AppShadows.card,
  );

  /// Bottom-navigation surface. Intentionally has no decorative border.
  static const BoxDecoration navigation = BoxDecoration(
    color: AppColors.navigationBackground,
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.navigation)),
    boxShadow: AppShadows.navigation,
  );

  static const BoxDecoration input = BoxDecoration(
    color: AppColors.inputBackground,
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.input)),
  );
}

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Soft elevation presets. Use shadows to establish hierarchy, not as borders.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: AppColors.highlightWhite,
      blurRadius: 8,
      offset: Offset(-2, -2),
    ),
  ];

  static const List<BoxShadow> iconBadge = [
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: AppColors.highlightWhite,
      blurRadius: 6,
      offset: Offset(-2, -2),
    ),
  ];

  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: AppColors.primaryGlow,
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> button = [
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> navigation = [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 20,
      offset: Offset(0, 5),
    ),
  ];

  // Preserve the existing soft emphasis geometry for small status elements.
  static List<BoxShadow> categoryAccent(Color color) => [
    BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 12),
  ];

  static List<BoxShadow> emptyStateAccent(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.08),
      blurRadius: 40,
      spreadRadius: 8,
    ),
  ];

  static List<BoxShadow> progressAccent(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> dialog = [
    BoxShadow(
      color: AppColors.shadowStrong,
      blurRadius: 28,
      offset: Offset(0, 12),
    ),
  ];
}

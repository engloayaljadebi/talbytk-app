import 'package:flutter/material.dart';

/// Central color palette for the Talbytk visual identity.
///
/// Change brand and semantic colors here. Widgets should consume these tokens
/// or the matching ThemeData color-scheme roles instead of defining local
/// color literals.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFFF1E1E);
  static const Color primaryDark = Color(0xFFD91414);
  static const Color primaryLight = Color(0x14FF1E1E);
  static const Color primaryGlow = Color(0x47FF1E1E);
  static const Color onPrimary = Colors.white;

  // Secondary
  static const Color secondary = Color(0xFF14161A);
  static const Color onSecondary = Colors.white;

  // App surfaces
  static const Color background = Color(0xFFF2F3F5);
  static const Color surface = Color(0xFFF8F9FB);
  static const Color surfaceSubtle = Color(0xFFF5F6F8);
  static const Color surfaceMuted = Color(0xFFECEEF2);
  static const Color surfaceSoft = Color(0xFFF6F7F9);
  static const Color surfaceElevated = Colors.white;
  static const Color iconBadgeBackground = Colors.white;
  static const Color inputBackground = Color(0xFFECEEF2);
  static const Color navigationBackground = Color(0xFFF7F7F8);
  static const Color navigationInactive = Color(0xFF7B818C);

  // Text
  static const Color textPrimary = Color(0xFF14161A);
  static const Color textSecondary = Color(0xFF7B818C);
  static const Color textTertiary = Color(0xFF71717A);
  static const Color textMuted = Color(0xFF52525B);
  static const Color textHint = Color(0xFF8C929D);

  // Functional separators. Prefer spacing and surface contrast over borders.
  static const Color border = Color(0xFFE3E6EC);
  static const Color borderSubtle = Color(0xFFEAECF0);
  static const Color divider = Color(0xFFE3E6EC);
  static const Color highlightWhite = Color(0xE6FFFFFF);

  // Status colors remain semantically independent from the brand color.
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Brand accents used in promotional surfaces and media overlays.
  static const Color promotionalAccent = Color(0xFF9B1B37);
  static const Color promotionalOverlay = Color(0x559B1B37);
  static const Color onImage = Color(0x99FFFFFF);

  // High-contrast feedback surfaces (independent of brand).
  static const Color successStrong = Color(0xFF388E3C);
  static const Color errorStrong = Color(0xFFD32F2F);
  static const Color warningStrong = Color(0xFFEF6C00);
  static const Color busyStrong = Color(0xFF455A64);

  // Order lifecycle colors retain their established meanings.
  static const Color orderPending = Colors.orange;
  static const Color orderResponses = Colors.blue;
  static const Color orderSelected = Colors.teal;
  static const Color orderFulfillment = Colors.indigo;
  static const Color orderPartial = Colors.purple;
  static const Color orderCompleted = Colors.green;
  static const Color orderCancelled = Colors.red;
  static const Color orderExpired = Colors.grey;

  // Neutral media placeholders and selection backgrounds.
  static const Color mediaPlaceholder = Color(0xFFEEEEEE);
  static const Color mediaLoading = Color(0xFFF5F5F5);
  static const Color mediaIcon = Color(0xFF9E9E9E);
  static const Color sheetHandle = Color(0xFFE0E0E0);
  static const Color onPrimaryMuted = Colors.white70;

  // Disabled and overlay states
  static const Color disabled = Color(0xFFD1D5DB);
  static const Color overlay = Color(0x80000000);

  // Elevation colors
  static const Color shadow = Color(0xFF000000);
  static const Color shadowSoft = Color(0x0D000000);
  static const Color shadowMedium = Color(0x14000000);
  static const Color shadowStrong = Color(0x1A000000);
}

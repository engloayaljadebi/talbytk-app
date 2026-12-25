import 'package:flutter/material.dart';

/// Central typography scale for all Talbytk screens and shared components.
class AppTextStyles {
  AppTextStyles._();

  static final TextStyle displayLarge = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 28,
    fontWeight: FontWeight.bold,
    height: 1.2,
  );

  static final TextStyle displayMedium = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    height: 1.2,
  );

  static final TextStyle displaySmall = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 22,
    fontWeight: FontWeight.bold,
    height: 1.2,
  );

  static final TextStyle headlineLarge = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 21,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle headlineMedium = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 19,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle headlineSmall = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle titleLarge = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle titleMedium = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 15.5,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle titleSmall = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle bodyLarge = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 14.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static final TextStyle bodyMedium = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 13,
    fontWeight: FontWeight.normal,
    height: 1.4,
  );

  static final TextStyle bodySmall = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 11.5,
    fontWeight: FontWeight.normal,
    height: 1.35,
  );

  static final TextStyle labelLarge = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 13,
    fontWeight: FontWeight.bold,
  );

  static final TextStyle labelMedium = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle labelSmall = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 10,
    fontWeight: FontWeight.w500,
  );

  // Component-specific styles are still sourced from the same IBM Plex Sans Arabic family.
  static final TextStyle button = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle navigationLabel = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1,
  );

  static final TextStyle badge = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 8,
    fontWeight: FontWeight.w700,
    height: 1,
  );

  /// The one text scale applied by [AppTheme].
  static final TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}

// Numeric typography tokens used by screen-specific styles.
// Keeping these values here preserves existing visual sizes while allowing
// a single-point adjustment across the application.
class AppFontSizes {
  AppFontSizes._();

  static const double micro = 8;
  static const double tiny = 10;
  static const double caption = 11;
  static const double captionCompact = 11.5;
  static const double small = 12;
  static const double smallPlus = 13;
  static const double body = 14;
  static const double bodyCompact = 14.5;
  static const double bodyMedium = 15;
  static const double bodyLarge = 16;
  static const double titleSmall = 17;
  static const double title = 18;
  static const double titleLarge = 19;
  static const double heading = 20;
  static const double headingPlus = 21;
  static const double headingLarge = 22;
  static const double displaySmall = 23;
  static const double display = 24;
}

class AppFontWeights {
  AppFontWeights._();

  static const FontWeight thin = FontWeight.w100;
  static const FontWeight extraLight = FontWeight.w200;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;
}

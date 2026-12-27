import 'package:flutter/material.dart';

/// Exact brand colors and asset paths extracted from the official Talbytk logo.
abstract final class TalbytkBrand {
  /// Crimson red sampled from the upper swoosh of the logo mark.
  static const Color red = Color(0xFFDE1B2A);

  /// Deep navy blue sampled from the lower curve and wordmark.
  static const Color navy = Color(0xFF0D1F3B);

  /// Full logo (mark + Arabic & English wordmarks) on a transparent canvas.
  static const String logoFull = 'assets/images/logo.png';

  /// Square transparent icon mark only.
  static const String logoMark = 'assets/images/logo_mark.png';

  /// Red swoosh layer aligned pixel-for-pixel with [logoMarkNavy].
  static const String logoMarkRed = 'assets/images/logo_mark_red.png';

  /// Navy curve layer aligned pixel-for-pixel with [logoMarkRed].
  static const String logoMarkNavy = 'assets/images/logo_mark_navy.png';

  /// Transparent Arabic + English wordmark ("طلبيتك Talbytk").
  static const String logoWordmark = 'assets/images/logo_wordmark.png';
}

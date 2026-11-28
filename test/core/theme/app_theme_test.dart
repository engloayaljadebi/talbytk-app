import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('AppTheme central design tokens', () {
    test('uses the centralized brand and surface colors', () {
      final theme = AppTheme.light;

      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.onPrimary, AppColors.onPrimary);
      expect(theme.colorScheme.surface, AppColors.surface);
      expect(theme.colorScheme.surfaceContainer, AppColors.background);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
    });

    test('applies the centralized IBM Plex Sans Arabic typography scale', () {
      final theme = AppTheme.light;

      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        AppTextStyles.bodyMedium.fontFamily,
      );
      expect(
        theme.textTheme.titleLarge?.fontFamily,
        AppTextStyles.titleLarge.fontFamily,
      );
    });
  });
}

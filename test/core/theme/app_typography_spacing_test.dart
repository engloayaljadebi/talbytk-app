import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

void main() {
  group('Central typography and spacing tokens', () {
    test('spacing tokens preserve the established logical pixel values', () {
      expect(AppSpacing.micro, 2);
      expect(AppSpacing.xs, 4);
      expect(AppSpacing.compact, 6);
      expect(AppSpacing.sm, 8);
      expect(AppSpacing.smPlus, 10);
      expect(AppSpacing.md, 12);
      expect(AppSpacing.mdPlus, 14);
      expect(AppSpacing.lg, 16);
      expect(AppSpacing.lgPlus, 18);
      expect(AppSpacing.section, 20);
      expect(AppSpacing.xl, 24);
      expect(AppSpacing.xxl, 32);
      expect(AppSpacing.xxxl, 48);
    });

    test('font-size tokens preserve the existing typography scale', () {
      expect(AppFontSizes.micro, 8);
      expect(AppFontSizes.tiny, 10);
      expect(AppFontSizes.caption, 11);
      expect(AppFontSizes.captionCompact, 11.5);
      expect(AppFontSizes.small, 12);
      expect(AppFontSizes.smallPlus, 13);
      expect(AppFontSizes.body, 14);
      expect(AppFontSizes.bodyCompact, 14.5);
      expect(AppFontSizes.bodyMedium, 15);
      expect(AppFontSizes.bodyLarge, 16);
      expect(AppFontSizes.titleSmall, 17);
      expect(AppFontSizes.title, 18);
      expect(AppFontSizes.titleLarge, 19);
      expect(AppFontSizes.heading, 20);
      expect(AppFontSizes.headingPlus, 21);
      expect(AppFontSizes.headingLarge, 22);
      expect(AppFontSizes.displaySmall, 23);
      expect(AppFontSizes.display, 24);
    });

    test('font weights resolve to the intended Material weights', () {
      expect(AppFontWeights.regular, FontWeight.w400);
      expect(AppFontWeights.medium, FontWeight.w500);
      expect(AppFontWeights.semiBold, FontWeight.w600);
      expect(AppFontWeights.bold, FontWeight.w700);
      expect(AppFontWeights.extraBold, FontWeight.w800);
      expect(AppFontWeights.black, FontWeight.w900);
    });

    test(
      'feature presentation styles do not hardcode font sizes or weights',
      () {
        final files = Directory('lib/features')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'));

        final rawFontSize = RegExp(r'\bfontSize\s*:\s*\d+(?:\.\d+)?');
        final rawFontWeight = RegExp(r'\bfontWeight\s*:\s*FontWeight\.\w+');

        final sizeOffenders = <String>[];
        final weightOffenders = <String>[];

        for (final file in files) {
          final source = file.readAsStringSync();
          if (rawFontSize.hasMatch(source)) sizeOffenders.add(file.path);
          if (rawFontWeight.hasMatch(source)) weightOffenders.add(file.path);
        }

        expect(sizeOffenders, isEmpty);
        expect(weightOffenders, isEmpty);
      },
    );
  });
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_breakpoints.dart';

import '../../domain/entities/products_entity.dart';
import 'product_card.dart';

/// الشبكة الرسمية لبطاقات المنتجات.
///
/// تستخدم عمودين على الهواتف، ثم تزيد عدد الأعمدة تدريجياً على الشاشات
/// المتوسطة والواسعة. تبقى هندسة البطاقة نفسها مستخدمة في قسم أحدث المنتجات.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<ProductEntity> products;

  /// العدد الافتراضي للأعمدة على الشاشات الصغيرة.
  static const int crossAxisCount = 2;

  static const double horizontalPadding = 12;
  static const double verticalPadding = 12;

  static const double crossAxisSpacing = 12;
  static const double mainAxisSpacing = 12;

  /// النسبة المرجعية لاحتساب ارتفاع البطاقة عندما يسمح العرض بذلك.
  static const double childAspectRatio = 0.70;

  /// يحدد عدد الأعمدة وفق عرض مساحة المحتوى الفعلية.
  static int crossAxisCountFor(double availableWidth) {
    if (availableWidth >= AppBreakpoints.expanded) return 5;
    if (availableWidth >= AppBreakpoints.medium) return 4;
    if (availableWidth >= AppBreakpoints.compact) return 3;
    return crossAxisCount;
  }

  /// عرض البطاقة مع احتساب الحواف والمسافات بين الأعمدة.
  static double cardWidthFor(double availableWidth) {
    final columns = crossAxisCountFor(availableWidth);
    final spacingWidth = crossAxisSpacing * (columns - 1);
    final usableWidth = availableWidth - (horizontalPadding * 2) - spacingWidth;

    return math.max(0.0, usableWidth / columns).toDouble();
  }

  /// ارتفاع مرن يحافظ على مساحة كافية للنصوص وزر السلة عند تكبير الخط.
  static double cardHeightFor(
    double availableWidth, {
    double textScaleFactor = 1,
  }) {
    final safeTextScale = textScaleFactor.isFinite
        ? math.max(1.0, textScaleFactor)
        : 1.0;
    final aspectHeight = cardWidthFor(availableWidth) / childAspectRatio;
    final scaledMinimumHeight = 288 + ((safeTextScale - 1) * 112);

    return math.max(aspectHeight, scaledMinimumHeight).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;
        final columns = crossAxisCountFor(availableWidth);
        final textScaleFactor = MediaQuery.textScalerOf(context).scale(1);
        final cardExtent = cardHeightFor(
          availableWidth,
          textScaleFactor: textScaleFactor,
        );

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            horizontalPadding,
            verticalPadding,
            horizontalPadding,
            90,
          ),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
            mainAxisExtent: cardExtent,
          ),
          itemBuilder: (context, index) {
            final product = products[index];

            return ProductCard(key: ValueKey(product.id), product: product);
          },
        );
      },
    );
  }
}

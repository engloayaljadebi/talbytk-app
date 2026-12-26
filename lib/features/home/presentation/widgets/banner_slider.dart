import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_icons.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key, required this.onExploreProducts});

  final VoidCallback onExploreProducts;

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  static const _pageCount = 3;
  static const _imageUrl =
      'https://yemenmobile.com.ye/uploads/images/202410/image_753x_67183d0a346a0.webp';
  static const _imageUrl3 =
      'https://yemenmobile.com.ye/uploads/images/202410/image_753x_67183ca456e19.webp';

  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.animateToPage(
        (_currentPage + 1) % _pageCount,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _currentPage == 0
        ? AppColors.primary
        : AppColors.promotionalAccent;
    final inactiveColor = _currentPage == 0
        ? AppColors.onImage
        : AppColors.promotionalOverlay;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.section,
          AppSpacing.section,
          AppSpacing.section,
          0,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : math.max(
                    0.0,
                    MediaQuery.sizeOf(context).width - 2 * AppSpacing.section,
                  );
            final layout = _BannerLayout.resolve(context, width);

            return SizedBox(
              width: width,
              height: layout.height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView(
                      key: const ValueKey('home-ad-page-view'),
                      controller: _pageController,
                      onPageChanged: (index) {
                        if (!mounted) return;
                        setState(() => _currentPage = index);
                      },
                      children: [
                        _ProductsBannerSlide(
                          imageWidth: layout.logoWidth,
                          onExploreProducts: widget.onExploreProducts,
                        ),
                        _YemenMobileBannerSlide(
                          imageUrl: _imageUrl,
                          imageWidth: layout.promoImageWidth,
                        ),
                        _YemenMobileBannerSlide(
                          imageUrl: _imageUrl3,
                          imageWidth: layout.promoImageWidth,
                        ),
                      ],
                    ),
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      bottom: AppSpacing.sm,
                      child: IgnorePointer(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _pageCount,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: _currentPage == index
                                  ? AppSpacing.lg
                                  : AppSpacing.compact,
                              height: AppSpacing.compact,
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.micro,
                              ),
                              decoration: BoxDecoration(
                                color: _currentPage == index
                                    ? activeColor
                                    : inactiveColor,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Shared banner content and typography; no local color literals.
abstract final class _BannerContent {
  static const productsTitle = 'اكتشف المنتجات المتاحة لمتجرك';
  static const productsAction = 'استكشف المنتجات';
  // Keep the existing promotional copy and its test contract unchanged.
  static const promoTitle = 'وقتك اثمن ';
  static const promoSubtitle = 'اقل تكلفه ووقت اسرع ';

  static final productsTitleStyle = AppTextStyles.titleMedium.copyWith(
    inherit: false,
    color: AppColors.onPrimary,
    fontWeight: AppFontWeights.extraBold,
    height: 1.4,
  );
  static final actionStyle = AppTextStyles.labelMedium.copyWith(
    inherit: false,
    color: AppColors.onPrimary,
    fontSize: AppFontSizes.caption,
    fontWeight: AppFontWeights.bold,
    height: 1.4,
  );
  static final promoTitleStyle = AppTextStyles.titleLarge.copyWith(
    inherit: false,
    color: AppColors.promotionalAccent,
    fontSize: AppFontSizes.titleLarge,
    fontWeight: AppFontWeights.extraBold,
    height: 1.4,
  );
  static final promoSubtitleStyle = AppTextStyles.bodySmall.copyWith(
    inherit: false,
    color: AppColors.textSecondary,
    fontSize: AppFontSizes.caption,
  );
}

/// Banner-specific dimensions stay local; shared spacing uses design tokens.
class _BannerLayout {
  const _BannerLayout({
    required this.height,
    required this.logoWidth,
    required this.promoImageWidth,
  });

  static const double baseHeight = 142;
  static const double actionMinHeight = 48;
  static const double _logoMaxWidth = 82;
  static const double _promoMaxWidth = 130;
  static const contentPadding = EdgeInsetsDirectional.fromSTEB(
    AppSpacing.lg,
    AppSpacing.md,
    AppSpacing.lg,
    AppSpacing.xl,
  );

  final double height;
  final double logoWidth;
  final double promoImageWidth;

  static _BannerLayout resolve(BuildContext context, double width) {
    final contentWidth = math.max(0.0, width - 2 * AppSpacing.lg);
    final logoWidth = math.min(_logoMaxWidth, contentWidth * 0.28);
    final promoImageWidth = math.min(_promoMaxWidth, contentWidth * 0.40);
    final productsTextWidth = math.max(
      1.0,
      contentWidth - logoWidth - AppSpacing.md,
    );
    final promoTextWidth = math.max(
      1.0,
      contentWidth - promoImageWidth - AppSpacing.md,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);

    double textHeight(String text, TextStyle style, double maxWidth) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.rtl,
        textScaler: scaler,
        locale: locale,
      )..layout(maxWidth: maxWidth);
      final height = painter.height.ceilToDouble();
      painter.dispose();
      return height;
    }

    final actionHeight = math.max(
      actionMinHeight,
      textHeight(
            _BannerContent.productsAction,
            _BannerContent.actionStyle,
            math.max(1.0, productsTextWidth - 2 * AppSpacing.md),
          ) +
          2 * AppSpacing.sm,
    );
    final productsHeight =
        textHeight(
          _BannerContent.productsTitle,
          _BannerContent.productsTitleStyle,
          productsTextWidth,
        ) +
        AppSpacing.sm +
        actionHeight;
    final promoHeight =
        textHeight(
          _BannerContent.promoTitle,
          _BannerContent.promoTitleStyle,
          promoTextWidth,
        ) +
        AppSpacing.xs +
        textHeight(
          _BannerContent.promoSubtitle,
          _BannerContent.promoSubtitleStyle,
          promoTextWidth,
        );

    return _BannerLayout(
      height: math.max(
        baseHeight,
        math.max(productsHeight, promoHeight) +
            contentPadding.vertical +
            AppSpacing.xs,
      ),
      logoWidth: logoWidth,
      promoImageWidth: promoImageWidth,
    );
  }
}

class _ProductsBannerSlide extends StatelessWidget {
  const _ProductsBannerSlide({
    required this.imageWidth,
    required this.onExploreProducts,
  });

  final double imageWidth;
  final VoidCallback onExploreProducts;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondary,
      child: InkWell(
        onTap: onExploreProducts,
        child: Padding(
          padding: _BannerLayout.contentPadding,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _BannerContent.productsTitle,
                      textAlign: TextAlign.start,
                      style: _BannerContent.productsTitleStyle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FilledButton(
                        onPressed: onExploreProducts,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(
                            0,
                            _BannerLayout.actionMinHeight,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          elevation: 0,
                          visualDensity: VisualDensity.standard,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.button,
                            ),
                          ),
                        ),
                        child: Text(
                          _BannerContent.productsAction,
                          textAlign: TextAlign.center,
                          style: _BannerContent.actionStyle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              SizedBox(
                width: imageWidth,
                child: Image.asset(
                  'assets/icon/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.storefront_outlined,
                    size: AppIcons.extraLarge,
                    color: AppColors.onPrimaryMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _YemenMobileBannerSlide extends StatelessWidget {
  const _YemenMobileBannerSlide({
    required this.imageUrl,
    required this.imageWidth,
  });

  final String imageUrl;
  final double imageWidth;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: Padding(
        padding: _BannerLayout.contentPadding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _BannerContent.promoTitle,
                    style: _BannerContent.promoTitleStyle,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _BannerContent.promoSubtitle,
                    style: _BannerContent.promoSubtitleStyle,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: imageWidth,
              child: Image.network(
                imageUrl,
                key: ValueKey(imageUrl),
                fit: BoxFit.contain,
                alignment: Alignment.center,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.promotionalAccent,
                  size: AppIcons.extraLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

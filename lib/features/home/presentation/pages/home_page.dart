import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../../business/presentation/state/business_state.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../products/presentation/providers/products_provider.dart';
import '../widgets/home_skeletons.dart';
import '../widgets/widgets.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({
    super.key,
    required this.onViewProducts,
    required this.onOpenCart,
    required this.onOpenNotifications,
    this.onOpenAccount,
    this.onCompleteBusiness,
  });

  final VoidCallback onViewProducts;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenNotifications;
  final VoidCallback? onOpenAccount;
  final VoidCallback? onCompleteBusiness;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  String? _loadedNotificationsUserId;
  String? _scheduledNotificationsUserId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).state.user;
    final userId = user?.id.trim() ?? '';

    final cartQuantity = ref.watch(
      cartProvider.select((cart) => cart.totalQuantity),
    );

    final productsController = ref.watch(productDiscoveryProvider);
    final businessState = ref.watch(businessControllerProvider).state;
    final showCompleteBusinessBanner =
        userId.isNotEmpty &&
        businessState.status == BusinessLoadStatus.loaded &&
        businessState.businesses.isEmpty;
    final selectedCategory = productsController.state.selectedCategory;
    final homeCategoriesAsync = userId.isNotEmpty
        ? ref.watch(homeProductCategoriesProvider)
        : null;
    final categories = _mergeHomeCategories(
      catalogCategories:
          homeCategoriesAsync?.asData?.value
              .map((cat) => cat.nameAr)
              .toList(growable: false) ??
          const <String>[],
      productCategories: productsController.categories,
    );

    var unreadNotifications = 0;

    if (userId.isNotEmpty) {
      final notificationsController = ref.watch(notificationsProvider(userId));

      unreadNotifications = notificationsController.state.unreadCount;
      _ensureNotificationsLoaded(userId);
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            key: const ValueKey<String>('home-refresh-indicator'),
            color: AppColors.primary,
            backgroundColor: AppColors.surfaceElevated,
            onRefresh: () => _handleRefresh(userId),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: _HomeTopBar(
                    unreadNotifications: unreadNotifications,
                    onMenuSelected: _handleMenuAction,
                    onOpenNotifications:
                        userId.isEmpty ? null : widget.onOpenNotifications,
                    onOpenAccount: widget.onOpenAccount,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _HomeSearchRow(
                    controller: _searchController,
                    onSubmitted: _submitProductSearch,
                    onOpenFilters: widget.onViewProducts,
                  ),
                ),
                if (showCompleteBusinessBanner)
                  SliverToBoxAdapter(
                    child: _CompleteBusinessBanner(
                      onPressed: widget.onCompleteBusiness,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: BannerSlider(onExploreProducts: widget.onViewProducts),
                ),
                if (categories.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _HomeCategoriesSection(
                      categories: categories,
                      selectedCategory: selectedCategory,
                      onSelected: _openCategory,
                    ),
                  )
                else if ((homeCategoriesAsync?.isLoading ?? false) ||
                    (productsController.state.isLoading &&
                        !productsController.hasLoadedProducts))
                  const SliverToBoxAdapter(child: HomeCategoriesSkeleton()),
                SliverToBoxAdapter(
                  child: LatestProductsSection(onViewAll: widget.onViewProducts),
                ),
                SliverToBoxAdapter(
                  child: _HomeCartStrip(
                    quantity: cartQuantity,
                    onPressed: widget.onOpenCart,
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: AppSpacing.section),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<String> _mergeHomeCategories({
    required List<String> catalogCategories,
    required List<String> productCategories,
  }) {
    final seen = <String>{};
    final merged = <String>[];

    for (final raw in [...catalogCategories, ...productCategories]) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      final key = trimmed.toLowerCase();
      if (seen.add(key)) {
        merged.add(trimmed);
      }
    }

    return merged;
  }

  void _submitProductSearch(String value) {
    final query = value.trim();

    ref.read(productDiscoveryProvider).search(query);
    widget.onViewProducts();
  }

  void _openCategory(String category) {
    final controller = ref.read(productDiscoveryProvider);

    _searchController.clear();
    controller.clearAll();

    controller.applyFilters(
      category: category,
      brand: '',
      availability: controller.state.availability,
      minPrice: controller.minimumPrice,
      maxPrice: controller.maximumPrice,
    );

    widget.onViewProducts();
  }

  void _handleMenuAction(_HomeMenuAction action) {
    switch (action) {
      case _HomeMenuAction.products:
        widget.onViewProducts();
      case _HomeMenuAction.cart:
        widget.onOpenCart();
      case _HomeMenuAction.account:
        widget.onOpenAccount?.call();
    }
  }

  Future<void> _handleRefresh(String userId) async {
    final tasks = <Future<void>>[
      ref.read(productDiscoveryProvider).loadProducts(),
    ];

    if (userId.isNotEmpty) {
      tasks.add(
        ref
            .refresh(homeProductCategoriesProvider.future)
            .then<void>((_) {}, onError: (Object _) {}),
      );
      tasks.add(ref.read(notificationsProvider(userId)).load());
    }

    await Future.wait<void>(tasks);
  }

  void _ensureNotificationsLoaded(String userId) {
    if (_loadedNotificationsUserId == userId ||
        _scheduledNotificationsUserId == userId) {
      return;
    }

    _scheduledNotificationsUserId = userId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scheduledNotificationsUserId != userId) {
        return;
      }

      _scheduledNotificationsUserId = null;
      _loadedNotificationsUserId = userId;

      unawaited(ref.read(notificationsProvider(userId)).load());
    });
  }
}

enum _HomeMenuAction { products, cart, account }

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({
    required this.unreadNotifications,
    required this.onMenuSelected,
    required this.onOpenNotifications,
    required this.onOpenAccount,
  });

  final int unreadNotifications;
  final ValueChanged<_HomeMenuAction> onMenuSelected;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenAccount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.section,
        AppSpacing.md,
        AppSpacing.section,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          _CircleIconSurface(
            child: PopupMenuButton<_HomeMenuAction>(
              key: const ValueKey<String>('home-menu-action'),
              tooltip: 'القائمة',
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.menu_rounded,
                color: AppColors.textPrimary,
                size: 22,
              ),
              onSelected: onMenuSelected,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _HomeMenuAction.products,
                  child: Text('المنتجات'),
                ),
                PopupMenuItem(
                  value: _HomeMenuAction.cart,
                  child: Text('السلة'),
                ),
                PopupMenuItem(
                  value: _HomeMenuAction.account,
                  child: Text('الحساب'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              'طلبيتك',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headlineMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: AppFontWeights.bold,
              ),
            ),
          ),
          _CircleIconSurface(
            child: TalbytkNotificationBell(
              key: const ValueKey<String>('home-notifications-action'),
              unreadCount: unreadNotifications,
              iconColor: AppColors.textPrimary,
              iconSize: 22,
              tooltip: 'الإشعارات',
              onPressed: onOpenNotifications,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _HomeTopAction(
            key: const ValueKey<String>('home-account-action'),
            icon: Icons.person_outline_rounded,
            tooltip: 'الحساب',
            count: 0,
            onPressed: onOpenAccount,
          ),
        ],
      ),
    );
  }
}

class _CircleIconSurface extends StatelessWidget {
  const _CircleIconSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        shape: BoxShape.circle,
        boxShadow: AppShadows.iconBadge,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _HomeSearchRow extends StatelessWidget {
  const _HomeSearchRow({
    required this.controller,
    required this.onSubmitted,
    required this.onOpenFilters,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.section,
        AppSpacing.sm,
        AppSpacing.section,
        0,
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Expanded(
            child: AppCard(
              padding: EdgeInsets.zero,
              radius: AppRadius.card,
              shadows: AppShadows.card,
              child: SizedBox(
                height: 52,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.mdPlus,
                    end: AppSpacing.sm,
                  ),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: AppColors.textPrimary,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextField(
                          key: const ValueKey<String>('home-product-search'),
                          controller: controller,
                          textDirection: TextDirection.rtl,
                          textInputAction: TextInputAction.search,
                          textAlign: TextAlign.start,
                          onSubmitted: onSubmitted,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'ابحث عن منتج أو شركة...',
                            hintStyle: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        child: Icon(
                          Icons.mic_none_rounded,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 52,
            height: 52,
            child: Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: InkWell(
                onTap: onOpenFilters,
                borderRadius: BorderRadius.circular(AppRadius.button),
                child: const Tooltip(
                  message: 'الفلاتر',
                  child: Icon(
                    Icons.tune_rounded,
                    color: AppColors.onPrimary,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeCategoriesSection extends StatelessWidget {
  const _HomeCategoriesSection({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.section,
        AppSpacing.section,
        AppSpacing.section,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الأقسام',
            textAlign: TextAlign.start,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final category = categories[index];

                return _HomeCategoryChip(
                  key: ValueKey<String>('home-category-$category'),
                  label: category,
                  selected: selectedCategory == category,
                  onTap: () => onSelected(category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeCategoryChip extends StatelessWidget {
  const _HomeCategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppRadius.full);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surfaceElevated,
        borderRadius: borderRadius,
        boxShadow: selected ? null : AppShadows.button,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLarge.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.textPrimary,
                fontWeight: selected
                    ? AppFontWeights.bold
                    : AppFontWeights.medium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeCartStrip extends StatelessWidget {
  const _HomeCartStrip({required this.quantity, required this.onPressed});

  final int quantity;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppRadius.card);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.section,
        AppSpacing.section,
        AppSpacing.section,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: borderRadius,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          key: const ValueKey<String>('home-cart-action'),
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: onPressed,
            borderRadius: borderRadius,
            child: SizedBox(
              height: 58,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.onSecondary,
                      size: 22,
                    ),
                    const SizedBox(width: AppSpacing.smPlus),
                    Expanded(
                      child: Text(
                        'سلة التسوق',
                        textAlign: TextAlign.start,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: AppColors.onSecondary,
                          fontWeight: AppFontWeights.bold,
                        ),
                      ),
                    ),
                    if (quantity > 0)
                      Container(
                        height: 32,
                        constraints: const BoxConstraints(minWidth: 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          quantity > 99 ? '99+' : '$quantity',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.onPrimary,
                            height: 1,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompleteBusinessBanner extends StatelessWidget {
  const _CompleteBusinessBanner({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.section,
        AppSpacing.md,
        AppSpacing.section,
        0,
      ),
      child: AppCard(
        key: const ValueKey<String>('home-complete-business-banner'),
        color: AppColors.warning.withValues(alpha: 0.12),
        padding: const EdgeInsets.all(AppSpacing.md),
        shadows: const [],
        child: Row(
          children: [
            const Icon(
              Icons.storefront_outlined,
              color: AppColors.warningStrong,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.smPlus),
            Expanded(
              child: Text(
                'أكمل بيانات نشاطك التجاري لتتمكن من إرسال الطلبات والبيع.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: AppFontWeights.medium,
                ),
              ),
            ),
            if (onPressed != null) ...[
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                key: const ValueKey<String>('home-complete-business-button'),
                onPressed: onPressed,
                child: const Text('أكمل نشاطك'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HomeTopAction extends StatelessWidget {
  const _HomeTopAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.count,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _CircleIconSurface(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: tooltip,
            onPressed: onPressed,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: EdgeInsets.zero,
            icon: Icon(
              icon,
              size: 22,
              color: onPressed == null
                  ? AppColors.textHint
                  : AppColors.textPrimary,
            ),
          ),
          if (count > 0)
            PositionedDirectional(
              top: 2,
              end: 2,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: AppColors.surfaceElevated,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: AppTextStyles.badge.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

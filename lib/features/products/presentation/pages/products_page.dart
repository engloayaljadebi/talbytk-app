import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/widgets/app_widgets.dart';

import '../../../orders/presentation/widgets/order_card_surface.dart';
import '../providers/products_provider.dart';
import '../widgets/filter_button.dart';
import '../widgets/product_card_skeleton.dart';
import '../widgets/product_filter_sheet.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_list.dart';
import '../widgets/view_toggle.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    // التخلص من متحكم البحث عند إغلاق الصفحة.
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(productDiscoveryProvider);
    final state = controller.state;

    // Synchronize external Product Discovery search.
    //
    // Home وProductsPage يشتركان في نفس productDiscoveryProvider.
    // إذا بدأ البحث من Home يجب أن يظهر النص نفسه داخل TextField
    // حتى تتطابق حالة الواجهة مع نتائج Product Discovery.
    if (_searchController.text != state.search) {
      _searchController.value = TextEditingValue(
        text: state.search,
        selection: TextSelection.collapsed(offset: state.search.length),
      );
    }
    final canvasColor = ordersCanvasColor(Theme.of(context).colorScheme);
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: widget.embedded
          ? null
          : AppBar(
              title: const Text('المنتجات'),
              centerTitle: true,
              backgroundColor: canvasColor,
              surfaceTintColor: Colors.transparent,
              actions: [
                ViewToggle(
                  isGrid: state.isGrid,
                  onChanged: controller.changeView,
                ),
                FilterButton(
                  isActive: controller.hasActiveFilters,
                  onPressed: _openFilters,
                ),
              ],
            ),
      body: Column(
        children: [
          if (widget.embedded)
            Container(
              color: canvasColor,
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 12, 4),
              child: Row(
                children: [
                  Text(
                    'اكتشف المنتجات',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const Spacer(),
                  ViewToggle(
                    isGrid: state.isGrid,
                    onChanged: controller.changeView,
                  ),
                  FilterButton(
                    isActive: controller.hasActiveFilters,
                    onPressed: _openFilters,
                  ),
                ],
              ),
            ),
          Container(
            color: canvasColor,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.smPlus,
              AppSpacing.lg,
              AppSpacing.mdPlus,
            ),
            child: AppTextField(
              key: const ValueKey<String>('products-search-field'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: controller.search,
              hintText: 'ابحث بالاسم أو الشركة أو الفئة',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: state.search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح البحث',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        controller.search('');
                      },
                    ),
              fillColor: AppColors.surfaceMuted,
            ),
          ),
          if (controller.hasActiveFilters)
            Container(
              width: double.infinity,
              color: canvasColor,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.smPlus,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_alt_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${state.products.length} نتيجة بعد الفلترة',
                    style: const TextStyle(fontWeight: AppFontWeights.semiBold),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: controller.clearFilters,
                    child: const Text('مسح الفلاتر'),
                  ),
                ],
              ),
            ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final controller = ref.read(productDiscoveryProvider);
    final state = controller.state;

    if (state.isLoading && !controller.hasLoadedProducts) {
      return state.isGrid
          ? const ProductGridSkeleton()
          : const ProductListSkeleton();
    }

    if (state.errorMessage != null && !controller.hasLoadedProducts) {
      return _ProductsMessage(
        icon: Icons.cloud_off_rounded,
        title: state.errorMessage!,
        buttonText: 'إعادة المحاولة',
        onPressed: controller.loadProducts,
      );
    }

    final Widget content;

    if (state.products.isEmpty) {
      final hasCriteria = state.hasSearch || controller.hasActiveFilters;

      content = _ProductsMessage(
        icon: Icons.search_off_rounded,
        title: hasCriteria ? 'لا توجد منتجات مطابقة' : 'لا توجد منتجات حاليًا',
        buttonText: hasCriteria ? 'عرض كل المنتجات' : null,
        onPressed: hasCriteria ? _clearAll : null,
      );
    } else {
      content = state.isGrid
          ? ProductGrid(products: state.products)
          : ProductList(products: state.products);
    }

    if (state.errorMessage == null) {
      return content;
    }

    return Column(
      children: [
        _ProductsRefreshError(
          message: state.errorMessage!,
          onRetry: controller.loadProducts,
        ),
        Expanded(child: content),
      ],
    );
  }

  /// يفتح صفحة إضافة المنتج.
  ///
  /// عند حفظ المنتج، يقوم ProductsController بتحديث قائمة المنتجات،
  Future<void> _openFilters() async {
    final controller = ref.read(productDiscoveryProvider);
    final state = controller.state;

    if (controller.minimumPrice == 0 && controller.maximumPrice == 0) {
      return;
    }

    final result = await showModalBottomSheet<ProductFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ProductFilterSheet(
          categories: controller.categories,
          brands: controller.brands,
          governorates: controller.governorates,
          selectedCategory: state.selectedCategory,
          selectedBrand: state.selectedBrand,
          selectedGovernorate: state.selectedGovernorate,
          selectedAvailability: state.availability,
          minimumPrice: controller.minimumPrice,
          maximumPrice: controller.maximumPrice,
          selectedMinPrice: state.minPrice,
          selectedMaxPrice: state.maxPrice,
        );
      },
    );

    if (!mounted || result == null) return;

    controller.applyFilters(
      category: result.category,
      brand: result.brand,
      governorate: result.governorate,
      availability: result.availability,
      minPrice: result.minPrice,
      maxPrice: result.maxPrice,
    );
  }

  void _clearAll() {
    _searchController.clear();
    ref.read(productDiscoveryProvider).clearAll();
  }
}

class _ProductsMessage extends StatelessWidget {
  const _ProductsMessage({
    required this.icon,
    required this.title,
    this.buttonText,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String? buttonText;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 80),
      child: AppEmptyState(
        icon: icon,
        title: title,
        actionLabel: buttonText,
        onAction: onPressed,
        actionVariant: AppButtonVariant.secondary,
      ),
    );
  }
}

class _ProductsRefreshError extends StatelessWidget {
  const _ProductsRefreshError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Material(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.input),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

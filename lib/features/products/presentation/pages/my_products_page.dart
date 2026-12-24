import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_button.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_empty_state.dart';
import 'package:talbytk/core/widgets/app_loading_state.dart';
import 'package:talbytk/core/widgets/app_status_badge.dart';

import '../../domain/entities/products_entity.dart';
import '../providers/products_provider.dart';
import '../widgets/product_image.dart';
import 'add_product_page.dart';
import 'product_details_page.dart';

class MyProductsPage extends ConsumerStatefulWidget {
  const MyProductsPage({
    super.key,
    required this.businessId,
    required this.businessName,
    this.businessDescription,
    this.businessLocation,
  });

  final String businessId;
  final String businessName;
  final String? businessDescription;
  final String? businessLocation;

  @override
  ConsumerState<MyProductsPage> createState() => _MyProductsPageState();
}

class _MyProductsPageState extends ConsumerState<MyProductsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(supplierManagedProductsProvider(widget.businessId));
    await ref.read(supplierManagedProductsProvider(widget.businessId).future);
  }

  Future<void> _openProduct(ProductEntity product) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ProductDetailsPage(
          product: product,
          managedBusinessId: widget.businessId,
        ),
      ),
    );

    ref.invalidate(supplierManagedProductsProvider(widget.businessId));
  }

  Future<void> _createProduct() async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => AddProductPage(
          supplierId: widget.businessId,
          supplierName: widget.businessName,
        ),
      ),
    );

    ref.invalidate(supplierManagedProductsProvider(widget.businessId));
  }

  Future<void> _editProduct(ProductEntity product) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => AddProductPage(product: product),
      ),
    );

    ref.invalidate(supplierManagedProductsProvider(widget.businessId));
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(
      supplierManagedProductsProvider(widget.businessId),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('منتجاتي'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'إضافة منتج',
            onPressed: _createProduct,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: productsAsync.when(
        loading: () => _LoadingProfileShell(businessName: widget.businessName),
        error: (error, stackTrace) {
          return _ProfileErrorState(
            businessName: widget.businessName,
            businessId: widget.businessId,
            onRetry: () {
              ref.invalidate(
                supplierManagedProductsProvider(widget.businessId),
              );
            },
            onAddProduct: _createProduct,
          );
        },
        data: (products) {
          final businessStats = _buildStats(products);

          return SafeArea(
            child: Column(
              children: [
                _SupplierProfileHeader(
                  businessName: widget.businessName,
                  description: _extractDescription(),
                  location: _extractLocation(),
                  productCount: products.length,
                  stats: businessStats,
                ),
                const SizedBox(height: 14),
                _SupplierProfileActions(onAddProduct: _createProduct),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    shadows: null,
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    child: TabBar(
                      controller: _tabController,
                      labelColor: Theme.of(context).colorScheme.primary,
                      unselectedLabelColor: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant,
                      indicatorColor: Theme.of(context).colorScheme.primary,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(
                          icon: Icon(Icons.grid_view_rounded),
                          child: Text('المنتجات'),
                        ),
                        Tab(
                          icon: Icon(Icons.view_agenda_rounded),
                          child: Text('العرض'),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _ProductsGridTab(
                        products: products,
                        onRefresh: _refresh,
                        onProductTap: _openProduct,
                        onEditProduct: _editProduct,
                        onCreateProduct: _createProduct,
                      ),
                      _ProductShowcaseTab(
                        products: products,
                        onRefresh: _refresh,
                        onProductTap: _openProduct,
                        onEditProduct: _editProduct,
                        onCreateProduct: _createProduct,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String? _extractDescription() {
    final value = (widget.businessDescription ?? '').trim();
    return value.isEmpty ? null : value;
  }

  String? _extractLocation() {
    final value = (widget.businessLocation ?? '').trim();
    return value.isEmpty ? null : value;
  }

  List<_ProfileStat> _buildStats(List<ProductEntity> products) {
    final availableCount = products
        .where((product) => product.isAvailable)
        .length;
    final unavailableCount = products.length - availableCount;

    return [
      _ProfileStat(label: 'منتجات', value: '${products.length}'),
      _ProfileStat(label: 'متاحة', value: '$availableCount'),
      _ProfileStat(label: 'غير متاحة', value: '$unavailableCount'),
    ];
  }
}

class _ProfileStat {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;
}

class _SupplierProfileHeader extends StatelessWidget {
  const _SupplierProfileHeader({
    required this.businessName,
    required this.description,
    required this.location,
    required this.productCount,
    required this.stats,
  });

  final String businessName;
  final String? description;
  final String? location;
  final int productCount;
  final List<_ProfileStat> stats;

  String get _initial {
    final normalized = businessName.trim();
    if (normalized.isEmpty) {
      return 'م';
    }
    final first = normalized[0];
    return first.isEmpty ? 'م' : first;
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.section,
        AppSpacing.lg,
        AppSpacing.section,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 37,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(context).colorScheme.primary,
                child: Text(
                  _initial,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      businessName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: AppFontWeights.bold,
                      ),
                    ),
                    if (description != null &&
                        description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (location != null && location!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SupplierProfileStats(stats: stats),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              '$productCount منتج',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: AppFontWeights.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupplierProfileStats extends StatelessWidget {
  const _SupplierProfileStats({required this.stats});

  final List<_ProfileStat> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < stats.length; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              radius: AppRadius.md,
              shadows: null,
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: Column(
                children: [
                  Text(
                    stats[index].value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: AppFontWeights.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    stats[index].label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SupplierProfileActions extends StatelessWidget {
  const _SupplierProfileActions({required this.onAddProduct});

  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.section),
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              label: 'إضافة منتج',
              onPressed: onAddProduct,
              leadingIcon: Icons.add_rounded,
              size: AppButtonSize.regular,
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsGridTab extends StatelessWidget {
  const _ProductsGridTab({
    required this.products,
    required this.onRefresh,
    required this.onProductTap,
    required this.onEditProduct,
    required this.onCreateProduct,
  });

  final List<ProductEntity> products;
  final Future<void> Function() onRefresh;
  final Future<void> Function(ProductEntity) onProductTap;
  final Future<void> Function(ProductEntity) onEditProduct;
  final VoidCallback onCreateProduct;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.section,
            AppSpacing.xl,
            AppSpacing.section,
            AppSpacing.xxl,
          ),
          children: [
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 280,
              child: AppEmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'لا توجد منتجات حتى الآن',
                message: 'ابدأ بإضافة أول منتج لعرضه في ملفك التجاري.',
                actionLabel: 'إضافة منتج',
                onAction: onCreateProduct,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth < 360 ? 3 : 4;

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.section,
            ),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: AppSpacing.smPlus,
              crossAxisSpacing: AppSpacing.smPlus,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              return _ManagedProductGridTile(
                key: ValueKey('managed-product-grid-tile-${product.id}'),
                product: product,
                onTap: () => onProductTap(product),
                onEdit: () => onEditProduct(product),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProductShowcaseTab extends StatelessWidget {
  const _ProductShowcaseTab({
    required this.products,
    required this.onRefresh,
    required this.onProductTap,
    required this.onEditProduct,
    required this.onCreateProduct,
  });

  final List<ProductEntity> products;
  final Future<void> Function() onRefresh;
  final Future<void> Function(ProductEntity) onProductTap;
  final Future<void> Function(ProductEntity) onEditProduct;
  final VoidCallback onCreateProduct;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.section,
            AppSpacing.xl,
            AppSpacing.section,
            AppSpacing.xxl,
          ),
          children: [
            SizedBox(
              height: 280,
              child: AppEmptyState(
                icon: Icons.view_agenda_rounded,
                title: 'لا توجد عناصر للعرض بعد',
                message: 'أضف منتجًا ليظهر في هذا العرض.',
                actionLabel: 'إضافة منتج',
                onAction: onCreateProduct,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.section,
        ),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return _ShowcaseCard(
            product: product,
            onTap: () => onProductTap(product),
            onEdit: () => onEditProduct(product),
          );
        },
      ),
    );
  }
}

class _ManagedProductGridTile extends StatelessWidget {
  const _ManagedProductGridTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onEdit,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      radius: AppRadius.card,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ProductImage(imageUrl: product.displayImagePath),
                ),
                if (!product.isAvailable)
                  PositionedDirectional(
                    end: 8,
                    top: 8,
                    child: const AppStatusBadge(
                      label: 'غير متاح',
                      tone: AppStatusTone.neutral,
                      compact: true,
                    ),
                  ),
                if (product.needsSync)
                  PositionedDirectional(
                    start: 8,
                    top: 8,
                    child: AppStatusBadge(
                      label: _syncLabel(product),
                      tone: product.syncStatus == ProductSyncStatus.failed
                          ? AppStatusTone.error
                          : AppStatusTone.warning,
                      compact: true,
                    ),
                  ),
                PositionedDirectional(
                  end: 4,
                  bottom: 4,
                  child: Material(
                    color: theme.colorScheme.surface.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    elevation: 1,
                    child: IconButton(
                      key: ValueKey('managed-product-edit-${product.id}'),
                      tooltip: 'تعديل المنتج',
                      onPressed: onEdit,
                      iconSize: 16,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.edit_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.price.toStringAsFixed(0)} ر.ي',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShowcaseCard extends StatelessWidget {
  const _ShowcaseCard({
    required this.product,
    required this.onTap,
    required this.onEdit,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDiscount = product.discount > 0;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      radius: AppRadius.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 290,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ProductImage(imageUrl: product.displayImagePath),
                ),
                PositionedDirectional(
                  start: 12,
                  top: 12,
                  child: AppStatusBadge(
                    label: product.isAvailable ? 'متاح' : 'غير متاح',
                    tone: product.isAvailable
                        ? AppStatusTone.success
                        : AppStatusTone.neutral,
                    compact: true,
                  ),
                ),
                if (product.needsSync)
                  PositionedDirectional(
                    end: 12,
                    top: 12,
                    child: AppStatusBadge(
                      label: _syncLabel(product),
                      tone: product.syncStatus == ProductSyncStatus.failed
                          ? AppStatusTone.error
                          : AppStatusTone.warning,
                      compact: true,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lgPlus,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${product.price.toStringAsFixed(0)} ر.ي',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: AppFontWeights.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (hasDiscount)
                      AppStatusBadge(
                        label: '${product.discount.toStringAsFixed(0)}% خصم',
                        tone: AppStatusTone.primary,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.isAvailable ? 'متاح الآن' : 'غير متاح حاليًا',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: product.isAvailable
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: AppFontWeights.semiBold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'تعديل المنتج',
                      onPressed: onEdit,
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.primary,
                        minimumSize: const Size(34, 34),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _syncLabel(ProductEntity product) {
  switch (product.syncStatus) {
    case ProductSyncStatus.pendingCreate:
    case ProductSyncStatus.pendingUpdate:
      return 'بانتظار المزامنة';
    case ProductSyncStatus.pendingDelete:
      return 'بانتظار الحذف';
    case ProductSyncStatus.failed:
      return 'تعذر التحديث';
    case ProductSyncStatus.synced:
      return 'تمت المزامنة';
  }
}

class _LoadingProfileShell extends StatelessWidget {
  const _LoadingProfileShell({required this.businessName});

  final String businessName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        children: [
          AppCard(
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            shadows: null,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.section,
              AppSpacing.lg,
              AppSpacing.section,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 18,
                        width: 170,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: 220,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            child: AppCard(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shadows: null,
              padding: EdgeInsets.zero,
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Expanded(
            child: AppLoadingState(
              message: 'جارٍ تحميل المنتجات',
              compact: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileErrorState extends StatelessWidget {
  const _ProfileErrorState({
    required this.businessName,
    required this.businessId,
    required this.onRetry,
    required this.onAddProduct,
  });

  final String businessName;
  final String businessId;
  final VoidCallback onRetry;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.section,
          AppSpacing.lg,
          AppSpacing.section,
          AppSpacing.xxl,
        ),
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  businessName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'تعذر تحميل منتجات النشاط. حاول مرة أخرى.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'إعادة المحاولة',
                        onPressed: onRetry,
                        leadingIcon: Icons.refresh_rounded,
                        isExpanded: true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        label: 'إضافة منتج',
                        onPressed: onAddProduct,
                        leadingIcon: Icons.add_rounded,
                        variant: AppButtonVariant.secondary,
                        isExpanded: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

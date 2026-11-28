import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_button.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_empty_state.dart';
import 'package:talbytk/core/widgets/app_loading_state.dart';

import '../../../products/presentation/providers/products_provider.dart';
import '../../../products/presentation/widgets/product_grid.dart';
import '../../../supplier_discovery/domain/entities/supplier_candidate_entity.dart';
import '../../../supplier_follow/presentation/providers/supplier_follow_provider.dart';

/// Public customer view. Never uses owner-only BusinessController.show or
/// business-product management routes (which require an active membership).
class StoreProfilePage extends ConsumerWidget {
  const StoreProfilePage({super.key, required this.store});

  final SupplierCandidateEntity store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final follow = ref.watch(supplierFollowProvider(store.id));
    final discovery = ref.watch(productDiscoveryProvider);
    final allLoaded = discovery.loadedDiscoveryProducts;
    final products = allLoaded
        .where((p) => p.supplierId == store.id)
        .toList(growable: false);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الملف التجاري'), centerTitle: true),
      body: Column(
        children: [
          AppCard(
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lgPlus,
              AppSpacing.lgPlus,
              AppSpacing.lgPlus,
              AppSpacing.section,
            ),
            child: Column(
              children: [
                Container(
                  height: 76,
                  width: 76,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Icon(
                    Icons.storefront_rounded,
                    color: scheme.primary,
                    size: 37,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  store.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: AppFontWeights.extraBold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'متجر تجاري',
                  style: TextStyle(color: AppColors.textTertiary),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  key: const ValueKey<String>('store-follow-button'),
                  variant: AppButtonVariant.secondary,
                  onPressed: follow.canToggle
                      ? () async {
                          await follow.toggle();
                          if (!context.mounted) return;
                          if (follow.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(follow.errorMessage!)),
                            );
                          }
                        }
                      : null,
                  isLoading: follow.isLoading || follow.isUpdating,
                  loadingLabel: 'جارٍ التحديث...',
                  leadingIcon: follow.isFollowing == true
                      ? Icons.check_circle_outline
                      : Icons.add_rounded,
                  label: follow.isFollowing == true
                      ? 'تتم المتابعة'
                      : 'متابعة المتجر',
                ),
                if (follow.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: follow.loadStatus,
                    child: const Text('إعادة التحقق من المتابعة'),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.mdPlus,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'منتجات المتجر الظاهرة في الكتالوج',
                    style: TextStyle(fontWeight: AppFontWeights.bold),
                  ),
                ),
                Text(
                  '${products.length}',
                  style: const TextStyle(fontWeight: AppFontWeights.bold),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 5,
            ),
            child: Text(
              'المنتجات هنا من البيانات المحملة حاليًا؛ ليست بالضرورة جميع منتجات المتجر.',
              style: TextStyle(
                fontSize: AppFontSizes.small,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: discovery.state.isLoading && allLoaded.isEmpty
                ? const AppLoadingState()
                : products.isEmpty
                ? AppEmptyState(
                    title: discovery.state.errorMessage != null
                        ? 'تعذر تحميل منتجات الكتالوج حاليًا.'
                        : 'لا توجد منتجات لهذا المتجر ضمن الكتالوج المحمل.',
                    icon: Icons.inventory_2_outlined,
                  )
                : ProductGrid(products: products),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_empty_state.dart';
import 'package:talbytk/core/widgets/app_text_field.dart';

import '../../../orders/presentation/widgets/order_card_surface.dart';
import '../../../supplier_discovery/domain/entities/supplier_candidate_entity.dart';
import '../../../supplier_discovery/presentation/providers/supplier_discovery_provider.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../widgets/store_card_skeleton.dart';

/// Customer-facing list of supplier business accounts.
/// Reads the existing generated API /suppliers via SupplierDiscoveryController.
class StoresPage extends ConsumerStatefulWidget {
  const StoresPage({super.key});

  @override
  ConsumerState<StoresPage> createState() => _StoresPageState();
}

class _StoresPageState extends ConsumerState<StoresPage> {
  final TextEditingController _query = TextEditingController();
  bool _initialLoadPending = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initialLoadPending = false;
      ref.read(supplierDiscoveryControllerProvider).loadSuppliers();
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(supplierDiscoveryControllerProvider);
    final state = controller.state;
    final needle = _query.text.trim().toLowerCase();
    final stores = state.suppliers
        .where((store) => store.name.toLowerCase().contains(needle))
        .toList(growable: false);
    final showInitialSkeleton =
        state.suppliers.isEmpty &&
        (state.isLoading ||
            (_initialLoadPending && state.errorMessage == null));

    final canvasColor = ordersCanvasColor(Theme.of(context).colorScheme);

    return Column(
      children: [
        ColoredBox(
          color: canvasColor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.smPlus,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: AppTextField(
              key: const ValueKey<String>('stores-search'),
              controller: _query,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              hintText: 'ابحث عن متجر بالاسم',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح البحث',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _query.clear();
                        setState(() {});
                      },
                    ),
              fillColor: AppColors.surfaceMuted,
            ),
          ),
        ),
        if (state.isFromCache)
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: Row(
              children: [
                Icon(Icons.offline_bolt_outlined, size: 17),
                SizedBox(width: 8),
                Expanded(
                  child: Text('هذه قائمة محفوظة؛ قد تكون البيانات قديمة.'),
                ),
              ],
            ),
          ),
        Expanded(
          child: showInitialSkeleton
              ? const StoreCardsSkeleton()
              : state.errorMessage != null
              ? _StoresFeedback(
                  message: state.errorMessage!,
                  onRetry: controller.loadSuppliers,
                )
              : stores.isEmpty
              ? _StoresFeedback(
                  message: needle.isEmpty
                      ? 'لا توجد متاجر متاحة حاليًا'
                      : 'لا توجد متاجر مطابقة لبحثك',
                  onRetry: needle.isEmpty ? controller.loadSuppliers : null,
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await controller.loadSuppliers();
                  },
                  child: ListView.separated(
                    key: const ValueKey<String>('stores-list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.mdPlus,
                      AppSpacing.lg,
                      28,
                    ),
                    itemCount: stores.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) =>
                        _StoreTile(store: stores[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({required this.store});

  final SupplierCandidateEntity store;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: ValueKey<String>('store-${store.id}'),
      radius: AppRadius.card,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AccountPage(viewedStore: store),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'عرض الملف التجاري والمنتجات',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_left_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _StoresFeedback extends StatelessWidget {
  const _StoresFeedback({required this.message, this.onRetry});

  final String message;
  final Future<bool> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: message,
      icon: Icons.store_mall_directory_outlined,
      actionLabel: onRetry == null ? null : 'إعادة المحاولة',
      onAction: onRetry == null
          ? null
          : () {
              onRetry!();
            },
    );
  }
}

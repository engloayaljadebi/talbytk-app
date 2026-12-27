import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';

import '../../../orders/presentation/widgets/order_card_surface.dart';
import '../../../products/presentation/pages/products_page.dart';
import '../../../stores/presentation/pages/stores_page.dart';

/// One discovery destination in the existing five-tab shell.
/// No new bottom-navigation index or order/cart behavior is introduced.
class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});

  @override
  State<BrowsePage> createState() => BrowsePageState();
}

class BrowsePageState extends State<BrowsePage> {
  int _selectedIndex = 0;
  bool _storesVisited = false;

  /// Preserve existing Home > View Products navigation contract.
  void showProducts() {
    if (_selectedIndex != 0) setState(() => _selectedIndex = 0);
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1) _storesVisited = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canvasColor = ordersCanvasColor(Theme.of(context).colorScheme);

    return Scaffold(
      backgroundColor: canvasColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.section,
                AppSpacing.md,
                AppSpacing.section,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'تصفح',
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.section,
                0,
                AppSpacing.section,
                AppSpacing.sm,
              ),
              child: BrowseTabs(
                selectedIndex: _selectedIndex,
                onSelected: _selectTab,
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  const ProductsPage(embedded: true),
                  if (_storesVisited)
                    const StoresPage()
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Independent presentation widget for deterministic interaction tests.
class BrowseTabs extends StatelessWidget {
  const BrowseTabs({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('browse-tabs-segment'),
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.tab),
      ),
      child: Row(
        children: [
          Expanded(
            child: _BrowseTab(
              label: 'المنتجات',
              icon: Icons.inventory_2_outlined,
              selected: selectedIndex == 0,
              onTap: () => onSelected(0),
            ),
          ),
          Expanded(
            child: _BrowseTab(
              label: 'المتاجر',
              icon: Icons.storefront_outlined,
              selected: selectedIndex == 1,
              onTap: () => onSelected(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrowseTab extends StatelessWidget {
  const _BrowseTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppRadius.md);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? AppColors.surfaceElevated : Colors.transparent,
        borderRadius: borderRadius,
        boxShadow: selected ? AppShadows.button : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: selected
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: selected
                          ? AppFontWeights.bold
                          : AppFontWeights.medium,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

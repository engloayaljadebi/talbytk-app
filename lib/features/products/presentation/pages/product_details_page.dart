import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/features/cart/presentation/providers/cart_provider.dart';
import '../utils/product_cart_action.dart';
import 'package:talbytk/features/products/presentation/widgets/add_to_cart_button.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_status_badge.dart';
import '../../../supplier_follow/presentation/providers/supplier_follow_provider.dart';
import '../../domain/entities/products_entity.dart';
import '../providers/products_provider.dart';
import '../widgets/product_image.dart';
import 'add_product_page.dart';

enum _ProductAction { edit, delete }

class ProductDetailsPage extends ConsumerStatefulWidget {
  const ProductDetailsPage({
    super.key,
    required this.product,
    this.managedBusinessId,
  });

  final ProductEntity product;

  /// Business management context that authorized opening this Product.
  final String? managedBusinessId;

  @override
  ConsumerState<ProductDetailsPage> createState() {
    return _ProductDetailsPageState();
  }
}

class _ProductDetailsPageState extends ConsumerState<ProductDetailsPage> {
  late ProductEntity _product;

  bool _isProcessingCartAction = false;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  bool get _canManageProduct {
    final managedBusinessId = widget.managedBusinessId?.trim();

    return managedBusinessId != null &&
        managedBusinessId.isNotEmpty &&
        managedBusinessId == _product.supplierId.trim();
  }

  @override
  Widget build(BuildContext context) {
    final cartQuantity = ref.watch(
      cartProvider.select((cart) => cart.quantityOf(_product.id)),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تفاصيل المنتج'),
        centerTitle: true,
        actions: [
          if (_canManageProduct)
            PopupMenuButton<_ProductAction>(
              tooltip: 'إدارة المنتج',
              onSelected: (action) async {
                switch (action) {
                  case _ProductAction.edit:
                    await _openEditPage();
                    break;
                  case _ProductAction.delete:
                    await _confirmDelete();
                    break;
                }
              },
              itemBuilder: (context) {
                return [
                  PopupMenuItem(
                    value: _ProductAction.edit,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 10),
                        Text('تعديل المنتج'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: _ProductAction.delete,
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'حذف المنتج',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ];
              },
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: (MediaQuery.sizeOf(context).height * 0.30)
                  .clamp(156.0, 290.0)
                  .toDouble(),
              color: AppColors.surface,
              padding: const EdgeInsets.all(AppSpacing.xl),

              // يعرض الصورة المحلية أولًا ثم السحابية.
              child: ProductImage(imageUrl: _product.displayImagePath),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              28,
            ),
            sliver: SliverList.list(
              children: [
                _ProductHeader(product: _product),
                const SizedBox(height: 14),
                _ProductInformation(product: _product),
                const SizedBox(height: 14),
                _ProductIdentityCard(product: _product),
                const SizedBox(height: 14),

                AddToCartButton(
                  quantity: cartQuantity,
                  isProcessing: _isProcessingCartAction,
                  onPressed: _product.isAvailable ? _handleAddToCart : null,
                ),
                if (!_canManageProduct &&
                    _product.supplierId.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _SupplierFollowCard(businessId: _product.supplierId.trim()),
                ],
                const SizedBox(height: 14),
                _DescriptionCard(description: _product.description),
                if (_product.colors.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _ColorsCard(colors: _product.colors),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAddToCart() async {
    if (_isProcessingCartAction) {
      return;
    }

    await addProductWithFollowGate(
      context: context,
      ref: ref,
      product: _product,
      onProcessingChanged: (isProcessing) {
        if (!mounted) {
          return;
        }

        setState(() {
          _isProcessingCartAction = isProcessing;
        });
      },
    );
  }

  /// يفتح نفس نموذج المنتج في وضع التعديل.
  Future<void> _openEditPage() async {
    final updatedProduct = await Navigator.of(context).push<ProductEntity>(
      MaterialPageRoute<ProductEntity>(
        builder: (context) {
          return AddProductPage(product: _product);
        },
      ),
    );

    if (!mounted || updatedProduct == null) {
      return;
    }

    // نحدّث صفحة التفاصيل فورًا بالبيانات الجديدة.
    setState(() {
      _product = updatedProduct;
    });
  }

  /// يعرض رسالة تأكيد قبل تنفيذ الحذف.
  Future<void> _confirmDelete() async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('حذف المنتج'),
              content: Text('هل تريد حذف المنتج "${_product.name}"؟'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('حذف'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed || !mounted) {
      return;
    }

    try {
      await ref.read(productsProvider).deleteProduct(_product.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم حذف المنتج محليًا وستُزامن العملية عند توفر الإنترنت.',
          ),
        ),
      );

      // نغلق صفحة التفاصيل لأن المنتج لم يعد موجودًا في القائمة.
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تعذر حذف المنتج: $error')));
    }
  }
}

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: AppFontSizes.headingLarge,
                    height: 1.35,
                    fontWeight: AppFontWeights.extraBold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _AvailabilityBadge(isAvailable: product.isAvailable),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            product.brand,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppFontSizes.body,
              fontWeight: AppFontWeights.semiBold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '${_formatPrice(product.price)} ر.ي',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: AppFontSizes.display,
                  fontWeight: AppFontWeights.black,
                ),
              ),
              if (product.discount > 0) ...[
                const SizedBox(width: 10),
                AppStatusBadge(
                  label: 'خصم ${product.discount.toStringAsFixed(0)}%',
                  tone: AppStatusTone.primary,
                  compact: true,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.isAvailable});

  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    return AppStatusBadge(
      label: isAvailable ? 'متوفر' : 'غير متوفر',
      tone: isAvailable ? AppStatusTone.success : AppStatusTone.neutral,
      compact: true,
    );
  }
}

class _ProductInformation extends StatelessWidget {
  const _ProductInformation({required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: _InformationItem(
              icon: Icons.category_outlined,
              label: 'الفئة',
              value: product.category.isEmpty ? 'غير محددة' : product.category,
            ),
          ),
          Container(width: 1, height: 44, color: AppColors.divider),
          Expanded(
            child: _InformationItem(
              icon: Icons.star_rounded,
              label: 'التقييم',
              value: product.rating > 0
                  ? product.rating.toStringAsFixed(1)
                  : 'جديد',
            ),
          ),
          if (product.quantity > 0) ...[
            Container(width: 1, height: 44, color: AppColors.divider),
            Expanded(
              child: _InformationItem(
                icon: Icons.inventory_2_outlined,
                label: 'المخزون',
                value: '${product.quantity}',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductIdentityCard extends StatelessWidget {
  const _ProductIdentityCard({required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final supplierName = product.supplierName.trim();
    final supplierGovernorate = product.supplierGovernorate?.trim() ?? '';
    final supplierId = product.supplierId.trim();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'المورد',
            style: TextStyle(
              fontSize: AppFontSizes.titleSmall,
              fontWeight: AppFontWeights.extraBold,
            ),
          ),
          const SizedBox(height: 14),

          // بيانات المورد تأتي من Product Discovery contract نفسه،
          // لذلك لا نحتاج إلى Request إضافي لعرض التفاصيل الحالية.
          _IdentityRow(
            label: 'اسم المورد',
            value: supplierName.isEmpty ? 'غير متوفر' : supplierName,
          ),
          if (supplierGovernorate.isNotEmpty) ...[
            const SizedBox(height: 10),
            _IdentityRow(label: 'المحافظة', value: supplierGovernorate),
          ],
          const SizedBox(height: 10),
          _IdentityRow(
            label: 'معرف المورد',
            value: supplierId.isEmpty ? 'غير متوفر' : supplierId,
          ),
          const SizedBox(height: 10),
          _IdentityRow(label: 'معرف المنتج', value: product.id),
        ],
      ),
    );
  }
}

class _SupplierFollowCard extends ConsumerWidget {
  const _SupplierFollowCard({required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(supplierFollowProvider(businessId));
    final isFollowing = controller.isFollowing;
    final errorMessage = controller.errorMessage;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'متابعة المورد',
            style: TextStyle(
              fontSize: AppFontSizes.titleSmall,
              fontWeight: AppFontWeights.extraBold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'تابع المورد للاحتفاظ بعلاقة متابعة مباشرة معه داخل طلبيتك.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppFontSizes.smallPlus,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          if (controller.isLoading && isFollowing == null)
            const Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Text('جارٍ التحقق من حالة المتابعة...'),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: controller.canToggle
                    ? () async {
                        await controller.toggle();
                      }
                    : null,
                icon: controller.isUpdating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        isFollowing == true
                            ? Icons.check_circle_outline
                            : Icons.person_add_alt_1,
                      ),
                label: Text(
                  controller.isUpdating
                      ? 'جارٍ التحديث...'
                      : isFollowing == true
                      ? 'تتم المتابعة'
                      : 'متابعة المورد',
                ),
              ),
            ),
          if (errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              errorMessage,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: AppFontSizes.small,
                fontWeight: AppFontWeights.semiBold,
              ),
            ),
            TextButton.icon(
              onPressed: controller.isLoading || controller.isUpdating
                  ? null
                  : () async {
                      if (isFollowing == null) {
                        await controller.loadStatus();
                      } else {
                        await controller.toggle();
                      }
                    },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ],
      ),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppFontSizes.small,
              fontWeight: AppFontWeights.semiBold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SelectableText(
            value,
            style: const TextStyle(
              fontSize: AppFontSizes.smallPlus,
              fontWeight: AppFontWeights.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _InformationItem extends StatelessWidget {
  const _InformationItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 21, color: AppColors.primary),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppFontSizes.caption,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: AppFontSizes.smallPlus,
            fontWeight: AppFontWeights.bold,
          ),
        ),
      ],
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'وصف المنتج',
            style: TextStyle(
              fontSize: AppFontSizes.titleSmall,
              fontWeight: AppFontWeights.extraBold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description.trim().isEmpty
                ? 'لا توجد تفاصيل إضافية لهذا المنتج حاليًا.'
                : description,
            style: TextStyle(
              color: AppColors.textMuted,
              height: 1.6,
              fontSize: AppFontSizes.body,
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorsCard extends StatelessWidget {
  const _ColorsCard({required this.colors});

  final List<String> colors;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'الألوان المتوفرة',
            style: TextStyle(
              fontSize: AppFontSizes.titleSmall,
              fontWeight: AppFontWeights.extraBold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: colors
                .map((color) {
                  return Chip(
                    label: Text(color),
                    backgroundColor: AppColors.surfaceMuted,
                    side: BorderSide.none,
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

String _formatPrice(double price) {
  if (price == price.truncateToDouble()) return price.toStringAsFixed(0);
  return price.toStringAsFixed(2);
}

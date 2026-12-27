import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';

import '../../../cart/presentation/providers/cart_provider.dart';
import '../../domain/entities/products_entity.dart';
import '../pages/product_details_page.dart';
import '../utils/product_cart_action.dart';
import 'add_to_cart_button.dart';
import 'product_card_text_styles.dart';
import 'product_image.dart';
import 'product_price.dart';

/// بطاقة منتج داخل Product Discovery والرئيسية.
///
/// المسؤولية:
/// - عرض معلومات المنتج الأساسية (صورة 120، الاسم، الماركة، السعر).
/// - فتح Product Details عند الضغط على البطاقة.
/// - توفير زر إضافة مباشر للسلة مع Follow Gate.
/// - عرض كمية المنتج الحالية داخل السلة.
///
/// لا تحتوي هذه البطاقة على Business Logic خاص بالمتابعة؛
/// التدفق المركزي موجود في addProductWithFollowGate().
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard({super.key, required this.product});

  final ProductEntity product;

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  bool _isProcessingCartAction = false;

  ProductEntity get product => widget.product;

  @override
  Widget build(BuildContext context) {
    final cartQuantity = ref.watch(
      cartProvider.select((cart) => cart.quantityOf(product.id)),
    );
    final governorate = product.supplierGovernorate?.trim() ?? '';

    return AppCard(
      padding: EdgeInsets.zero,
      radius: AppRadius.card,
      shadows: AppShadows.card,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Grid يعطي ارتفاعًا bounded، بينما ListView يعطي ارتفاعًا unbounded.
          // لذلك لا نستخدم Flex child إلا عندما يكون الارتفاع محددًا.
          final bool hasBoundedHeight = constraints.hasBoundedHeight;

          return Column(
            mainAxisSize:
                hasBoundedHeight ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: _openDetails,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: ProductImage(imageUrl: product.displayImagePath),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.smPlus,
                        AppSpacing.smPlus,
                        AppSpacing.smPlus,
                        AppSpacing.xs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (governorate.isNotEmpty) ...[
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    governorate,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: ProductCardTextStyles.brand(context),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ProductCardTextStyles.name(context),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            product.brand,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ProductCardTextStyles.brand(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // في Grid نثبت صف السعر وزر الإضافة أسفل البطاقة.
              if (hasBoundedHeight) const Spacer(),

              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.smPlus,
                  0,
                  AppSpacing.smPlus,
                  AppSpacing.smPlus,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _openDetails,
                        child: ProductPrice(price: product.price),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AddToCartButton(
                      quantity: cartQuantity,
                      isProcessing: _isProcessingCartAction,
                      onPressed: product.isAvailable ? _handleAddToCart : null,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openDetails() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsPage(product: product),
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
      product: product,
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
}

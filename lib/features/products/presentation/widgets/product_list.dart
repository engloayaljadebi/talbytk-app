import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';

import '../../domain/entities/products_entity.dart';
import 'product_card.dart';

class ProductList extends StatelessWidget {
  const ProductList({super.key, required this.products});

  final List<ProductEntity> products;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        90,
      ),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = products[index];

        return ProductCard(key: ValueKey(product.id), product: product);
      },
    );
  }
}

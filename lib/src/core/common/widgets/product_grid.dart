import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/product_model.dart';
import '../../routes/app_pages.dart';
import '../../utils/responsive_layout.dart';
import '../main_app_controller/cart_controller.dart';
import 'product_card_widget.dart';

/// Responsive grid of [ProductCardWidget]s with standard tap / add behaviour.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = ResponsiveLayout.productGridColumns(width);
    final cart = Get.find<CartController>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = width >= 768 ? 20.0 : 12.0;
        final itemW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing + 4,
          children: [
            for (final p in products)
              SizedBox(
                width: itemW,
                child: ProductCardWidget(
                  product: p,
                  onTap: () => Get.toNamed(
                    '${AppRoutes.product}/${p.slug}',
                    arguments: p,
                  ),
                  onAddToCart: () => cart.addItem(p),
                ),
              ),
          ],
        );
      },
    );
  }
}

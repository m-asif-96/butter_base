import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../main_app_controller/wishlist_controller.dart';
import '../../models/product_model.dart';
import '../../utils/formatters.dart';
import 'bakery_image.dart';

/// Reusable bakery product card used across Home, Category, and Related sections.
class ProductCardWidget extends StatefulWidget {
  const ProductCardWidget({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
    this.showBadgeIndex,
  });

  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final int? showBadgeIndex;

  @override
  State<ProductCardWidget> createState() => _ProductCardWidgetState();
}

class _ProductCardWidgetState extends State<ProductCardWidget> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final discount = p.isOnSale
        ? AppFormatters.discountPercent(p.price, p.salePrice!)
        : 0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered ? AppColors.butterYellow : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.espresso.withValues(alpha: _hovered ? 0.09 : 0.03),
              blurRadius: _hovered ? 20 : 8,
              offset: Offset(0, _hovered ? 10 : 4),
            ),
          ],
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image area
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hovered ? 1.05 : 1.0,
                        duration: const Duration(milliseconds: 260),
                        child: BakeryImage(source: p.imageUrl),
                      ),
                      if (Get.isRegistered<WishlistController>())
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Obx(() {
                            final wl = Get.find<WishlistController>();
                            final saved = wl.contains(p.id);
                            return Material(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: const CircleBorder(),
                              child: IconButton(
                                tooltip: saved
                                    ? 'Remove from wishlist'
                                    : 'Save to wishlist',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => wl.toggle(p),
                                icon: Icon(
                                  saved
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 19,
                                  color: AppColors.strawberry,
                                ),
                              ),
                            );
                          }),
                        ),
                      if (discount > 0)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cherryRed,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '-$discount%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      else if (p.isNewArrival)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.butterYellow,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'FRESH',
                              style: TextStyle(
                                color: AppColors.espresso,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ),
                      if (!p.inStock)
                        Container(
                          color: Colors.black.withValues(alpha: 0.45),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Sold Out',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.espresso,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Text details
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            p.categoryName.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.strawberry,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.butterGold,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              p.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.28,
                      ),
                    ),
                    if (p.servings.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        p.servings,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                p.hasVariants
                                    ? 'From ${AppFormatters.price(p.fromPrice)}'
                                    : AppFormatters.price(p.effectivePrice),
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.isOnSale
                                      ? AppColors.cherryRed
                                      : AppColors.espresso,
                                ),
                              ),
                              if (p.isOnSale)
                                Text(
                                  AppFormatters.price(p.price),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton.filled(
                          onPressed: p.inStock ? widget.onAddToCart : null,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.butterYellow,
                            foregroundColor: AppColors.espresso,
                            minimumSize: const Size(34, 34),
                            padding: EdgeInsets.zero,
                          ),
                          tooltip: 'Add to cart',
                          icon: const Icon(Icons.add_rounded, size: 19),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

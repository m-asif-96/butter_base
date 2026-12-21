import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/product_card_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/product_model.dart';
import '../../../../core/utils/responsive_layout.dart';

/// Reusable centered product showcase section for Home ("Freshly Baked" & "Bestsellers").
class ProductsSectionWidget extends StatelessWidget {
  const ProductsSectionWidget({
    super.key,
    required this.eyebrow,
    required this.title,
    this.italicAccent,
    required this.subtitle,
    required this.products,
    required this.onProductTap,
    required this.onAddToCart,
    this.footnote,
  });

  final String eyebrow;
  final String title;
  final String? italicAccent;
  final String subtitle;
  final List<ProductModel> products;
  final ValueChanged<ProductModel> onProductTap;
  final ValueChanged<ProductModel> onAddToCart;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final width = MediaQuery.sizeOf(context).width;
    final cols = ResponsiveLayout.productGridColumns(width);
    final padding = ResponsiveLayout.horizontalPadding(width);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.maxContentWidth,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: padding,
            vertical: width >= 768 ? 60 : 40,
          ),
          child: Column(
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: AppColors.strawberry,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: title,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: width >= 768 ? 36 : 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                  children: [
                    if (italicAccent != null)
                      TextSpan(
                        text: ' $italicAccent',
                        style: GoogleFonts.playfairDisplay(
                          fontStyle: FontStyle.italic,
                          color: AppColors.cocoa,
                        ),
                      ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              LayoutBuilder(
                builder: (context, constraints) {
                  final spacing = width >= 768 ? 20.0 : 12.0;
                  final itemW =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing + 4,
                    children: products
                        .map(
                          (product) => SizedBox(
                            width: itemW,
                            child: ProductCardWidget(
                              product: product,
                              onTap: () => onProductTap(product),
                              onAddToCart: () => onAddToCart(product),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              if (footnote != null) ...[
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 44, height: 1, color: AppColors.borderStrong),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        footnote!,
                        style: GoogleFonts.playfairDisplay(
                          fontStyle: FontStyle.italic,
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    Container(width: 44, height: 1, color: AppColors.borderStrong),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

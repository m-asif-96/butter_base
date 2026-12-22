import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/announcement_bar_widget.dart';
import '../../../../core/common/main_app_controller/wishlist_controller.dart';
import '../../../../core/common/widgets/bakery_image.dart';
import '../../../../core/common/widgets/product_card_widget.dart';
import '../../../../core/common/widgets/store_footer_widget.dart';
import '../../../../core/common/widgets/store_header_widget.dart';
import '../../../../core/common/widgets/whatsapp_fab_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/product_model.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../home_module/widgets/mobile_nav_drawer.dart';
import '../controller/product_detail_controller.dart';

/// Butter Base Product Detail Page — matches shopify-custom product-detail.blade.php.
class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = ResponsiveLayout.horizontalPadding(width);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Obx(
        () => MobileNavDrawer(
          categories: controller.categories.toList(),
          onCategoryTap: controller.goToCategory,
          onCustomCakeTap: controller.goToCustomCake,
          onCartTap: controller.goToCart,
        ),
      ),
      body: Obx(() {
        final announcement = controller.announcement.value;
        final product = controller.product.value;

        return Stack(
          children: [
            Column(
              children: [
                if (announcement != null)
                  AnnouncementBarWidget(announcement: announcement),
                StoreHeaderWidget(
                  categories: controller.categories.toList(),
                  onHomeTap: controller.goToHome,
                  onCategoryTap: controller.goToCategory,
                  onCustomCakeTap: controller.goToCustomCake,
                  onCartTap: controller.goToCart,
                  onMenuTap: controller.openMenu,
                ),
                Expanded(
                  child: controller.isLoading.value
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.butterGold,
                          ),
                        )
                      : SingleChildScrollView(
                          controller: controller.scrollController,
                          child: Column(
                            children: [
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: AppConstants.maxContentWidth,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: padding,
                                      vertical: isDesktop ? 40 : 24,
                                    ),
                                    child: product == null
                                        ? _buildNotFound()
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _buildBreadcrumb(product),
                                              const SizedBox(height: 24),
                                              isDesktop
                                                  ? Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Expanded(
                                                          flex: 5,
                                                          child: _buildGallery(
                                                            product,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 48,
                                                        ),
                                                        Expanded(
                                                          flex: 5,
                                                          child: _buildDetails(
                                                            product,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _buildGallery(product),
                                                        const SizedBox(
                                                          height: 24,
                                                        ),
                                                        _buildDetails(product),
                                                      ],
                                                    ),
                                              if (controller
                                                  .frequentlyBought
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 48),
                                                _buildFrequentlyBought(),
                                              ],
                                              if (controller
                                                  .relatedProducts
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 60),
                                                _buildRelated(width),
                                              ],
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
                              StoreFooterWidget(
                                categories: controller.categories.toList(),
                                onCategoryTap: controller.goToCategory,
                                onCustomCakeTap: controller.goToCustomCake,
                                onCartTap: controller.goToCart,
                                onBackToTop: controller.scrollToTop,
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
            const Positioned(
              right: 18,
              bottom: 18,
              child: WhatsAppFabWidget(),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildBreadcrumb(ProductModel product) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          InkWell(
            onTap: controller.goToHome,
            child: const Text(
              'Home',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ),
          const Text('/', style: TextStyle(color: AppColors.textMuted)),
          InkWell(
            onTap: () => controller.goToCategorySlug(product.categorySlug),
            child: Text(
              product.categoryName,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Text('/', style: TextStyle(color: AppColors.textMuted)),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.espresso,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGallery(ProductModel product) {
    final images = product.allImages;
    return Obx(() {
      final idx = controller.activeImageIndex.value.clamp(0, images.length - 1);
      final discount = product.isOnSale
          ? AppFormatters.discountPercent(product.price, product.salePrice!)
          : 0;

      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  BakeryImage(source: images[idx]),
                  if (discount > 0)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cherryRed,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          'SAVE $discount%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (images.length > 1) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final active = index == idx;
                  return InkWell(
                    onTap: () => controller.selectImage(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 76,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active
                              ? AppColors.butterGold
                              : AppColors.border,
                          width: active ? 2.4 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: BakeryImage(source: images[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _buildDetails(ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.strawberrySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                product.categoryName.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.strawberry,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.star_rounded, size: 17, color: AppColors.butterGold),
            const SizedBox(width: 3),
            Text(
              '${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                product.name,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                  height: 1.15,
                ),
              ),
            ),
            Obx(() {
              final saved =
                  Get.find<WishlistController>().contains(product.id);
              return IconButton(
                tooltip: saved ? 'Remove from wishlist' : 'Save to wishlist',
                onPressed: controller.toggleWishlist,
                icon: Icon(
                  saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: AppColors.strawberry,
                  size: 28,
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 14),
        Obx(() {
          final compare = controller.currentComparePrice;
          return Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                AppFormatters.price(controller.currentPrice),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: compare != null
                      ? AppColors.cherryRed
                      : AppColors.espresso,
                ),
              ),
              if (compare != null)
                Text(
                  AppFormatters.price(compare),
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          );
        }),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  product.inStock
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  size: 16,
                  color: product.inStock ? AppColors.success : AppColors.error,
                ),
                const SizedBox(width: 5),
                Text(
                  product.inStock
                      ? 'In Stock (${product.stock} available)'
                      : 'Currently Sold Out',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: product.inStock
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ],
            ),
            if (product.servings.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.butterTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.butterYellow),
                ),
                child: Text(
                  product.servings,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.espresso,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          product.description,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.textSecondary,
            height: 1.62,
          ),
        ),
        if (product.hasVariants) ...[
          const SizedBox(height: 22),
          _optionLabel('Choose Size'),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in product.variants)
                  ChoiceChip(
                    label: Text('${v.label}  •  ${AppFormatters.price(v.effectivePrice)}'),
                    selected: controller.selectedVariant.value == v,
                    onSelected: (_) => controller.selectVariant(v),
                    selectedColor: AppColors.butterTint,
                    side: BorderSide(
                      color: controller.selectedVariant.value == v
                          ? AppColors.butterGold
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (product.flavours.isNotEmpty) ...[
          const SizedBox(height: 18),
          _optionLabel('Choose Flavour'),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in product.flavours)
                  ChoiceChip(
                    label: Text(f),
                    selected: controller.selectedFlavour.value == f,
                    onSelected: (_) => controller.selectFlavour(f),
                    selectedColor: AppColors.butterTint,
                    side: BorderSide(
                      color: controller.selectedFlavour.value == f
                          ? AppColors.butterGold
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (product.allowsCakeMessage) ...[
          const SizedBox(height: 18),
          _optionLabel('Message on Cake (free)'),
          TextField(
            controller: controller.cakeMessageController,
            maxLength: 40,
            decoration: const InputDecoration(
              hintText: 'e.g. Happy Birthday Ayesha!',
            ),
          ),
        ],
        const SizedBox(height: 22),
        const Text(
          'Optional Special Note',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.espresso,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller.noteController,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText:
                'e.g. allergies, ribbon colour, candles',
          ),
        ),
        const SizedBox(height: 22),

        // Quantity + Add to Bag row
        if (product.inStock)
          Obx(
            () => Row(
              children: [
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.borderStrong),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: controller.decrementQty,
                        icon: const Icon(Icons.remove_rounded, size: 19),
                        tooltip: 'Decrease quantity',
                      ),
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${controller.quantity.value}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.espresso,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: controller.incrementQty,
                        icon: const Icon(Icons.add_rounded, size: 19),
                        tooltip: 'Increase quantity',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: controller.addToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cocoa,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 19),
                      label: const Text('Add to Bag'),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: null,
              child: const Text('Sold Out'),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: controller.orderOnWhatsApp,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.success,
              side: const BorderSide(color: AppColors.success),
            ),
            icon: const Icon(Icons.chat_rounded, size: 18),
            label: const Text('Order / Customize on WhatsApp'),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            children: [
              _GuaranteeRow(
                icon: Icons.verified_outlined,
                text: 'Baked fresh with real butter — no shortcuts.',
              ),
              SizedBox(height: 8),
              _GuaranteeRow(
                icon: Icons.local_shipping_outlined,
                text: 'Carefully packed delivery with Cash on Delivery option.',
              ),
              SizedBox(height: 8),
              _GuaranteeRow(
                icon: Icons.schedule_rounded,
                text: 'Recommended 24–48h notice for celebration cakes.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'SKU: ${product.sku}',
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildFrequentlyBought() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Obx(() {
        final selectedCount = controller.fbtSelected.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Frequently Bought Together',
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 12),
            for (final x in controller.frequentlyBought)
              CheckboxListTile(
                value: controller.fbtSelected.contains(x.id),
                onChanged: (_) => controller.toggleFbt(x.id),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.cocoa,
                secondary: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: BakeryImage(source: x.imageUrl, width: 48, height: 48),
                ),
                title: Text(
                  x.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.espresso,
                  ),
                ),
                subtitle: Text(AppFormatters.price(x.effectivePrice)),
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Extras total: ${AppFormatters.price(controller.fbtTotal)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed:
                      selectedCount == 0 ? null : controller.addFbtToCart,
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: Text('Add $selectedCount to Bag'),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildRelated(double width) {
    final cols = ResponsiveLayout.productGridColumns(width);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You May Also Like',
          style: GoogleFonts.playfairDisplay(
            fontSize: width >= 768 ? 30 : 24,
            fontWeight: FontWeight.w700,
            color: AppColors.espresso,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final spacing = width >= 768 ? 20.0 : 12.0;
            final itemW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing + 4,
              children: controller.relatedProducts
                  .map(
                    (p) => SizedBox(
                      width: itemW,
                      child: ProductCardWidget(
                        product: p,
                        onTap: () => controller.goToProduct(p),
                        onAddToCart: () => controller.addRelatedToCart(p),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNotFound() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.cake_outlined, size: 48, color: AppColors.crustBrown),
          const SizedBox(height: 14),
          Text(
            'Treat not found',
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This item may have sold out or moved to a new menu.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: controller.goToHome,
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }
  Widget _optionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.espresso,
          ),
        ),
      );

}

class _GuaranteeRow extends StatelessWidget {
  const _GuaranteeRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.cocoa),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

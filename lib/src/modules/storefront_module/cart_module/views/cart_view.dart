import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/common/widgets/add_ons_strip.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/announcement_bar_widget.dart';
import '../../../../core/common/widgets/bakery_image.dart';
import '../../../../core/common/widgets/store_footer_widget.dart';
import '../../../../core/common/widgets/store_header_widget.dart';
import '../../../../core/common/widgets/whatsapp_fab_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../home_module/widgets/mobile_nav_drawer.dart';
import '../controller/cart_page_controller.dart';

/// Butter Base Shopping Bag Page (`/cart`) matching shopify-custom cart-page.blade.php.
class CartView extends GetView<CartPageController> {
  const CartView({super.key});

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
          onCartTap: () {},
        ),
      ),
      body: Obx(() {
        final announcement = controller.announcement.value;
        final items = controller.cart.items;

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
                  onCartTap: controller.scrollToTop,
                  onMenuTap: controller.openMenu,
                ),
                Expanded(
                  child: SingleChildScrollView(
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your Bag',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: isDesktop ? 38 : 28,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.espresso,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    items.isEmpty
                                        ? 'Your Butter Base bag is empty.'
                                        : '${controller.cart.totalCount} fresh ${controller.cart.totalCount == 1 ? 'item' : 'items'} ready for baking.',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  if (items.isEmpty)
                                    _buildEmptyBag()
                                  else if (isDesktop)
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          flex: 7,
                                          child: Column(
                                            children: [
                                              _buildItemList(items),
                                              const AddOnsStrip(),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 28),
                                        Expanded(
                                          flex: 4,
                                          child: _buildSummary(),
                                        ),
                                      ],
                                    )
                                  else
                                    Column(
                                      children: [
                                        _buildItemList(items),
                                        const AddOnsStrip(),
                                        const SizedBox(height: 24),
                                        _buildSummary(),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        StoreFooterWidget(
                          categories: controller.categories.toList(),
                          onCategoryTap: controller.goToCategory,
                          onCustomCakeTap: controller.goToCustomCake,
                          onCartTap: controller.scrollToTop,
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

  Widget _buildEmptyBag() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppColors.butterTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 40,
              color: AppColors.cocoa,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Nothing sweet in here yet!',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore our freshly baked cupcakes, brownies, cookies & custom cakes.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton(
                onPressed: controller.goToHome,
                child: const Text('Browse Bakery Menu'),
              ),
              OutlinedButton.icon(
                onPressed: controller.goToCustomCake,
                icon: const Icon(Icons.cake_outlined, size: 17),
                label: const Text('Design a Custom Cake'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemList(List<CartItemModel> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 24),
        itemBuilder: (context, index) {
          final item = items[index];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => controller.goToProductSlug(item.product.slug),
                borderRadius: BorderRadius.circular(14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BakeryImage(
                    source: item.product.imageUrl,
                    width: 88,
                    height: 88,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () => controller
                                    .goToProductSlug(item.product.slug),
                                child: Text(
                                  item.product.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.espresso,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.optionsLabel.isNotEmpty
                                    ? item.optionsLabel
                                    : item.product.categoryName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.strawberry,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if ((item.cakeMessage ?? '').isNotEmpty)
                                Text(
                                  'On cake: "${item.cakeMessage}"',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => controller.cart.removeAt(index),
                          tooltip: 'Remove item',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    if (item.customNote != null &&
                        item.customNote!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.butterTint,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.butterYellow.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          item.customNote!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.espresso,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.borderStrong),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                icon: const Icon(Icons.remove_rounded, size: 16),
                                onPressed: () =>
                                    controller.cart.decrement(index),
                              ),
                              Text(
                                '${item.quantity}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                icon: const Icon(Icons.add_rounded, size: 16),
                                onPressed: () =>
                                    controller.cart.increment(index),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          AppFormatters.price(item.subtotal),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.espresso,
                          ),
                        ),
                      ],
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

  Widget _buildSummary() {
    final remaining = controller.remainingForFreeDelivery;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.butterYellow.withValues(alpha: 0.7),
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: remaining == 0
                  ? AppColors.successSoft
                  : AppColors.butterTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              remaining == 0
                  ? '🎉 You unlocked Free Local Delivery!'
                  : 'Add ${AppFormatters.price(remaining)} more for Free Local Delivery.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: remaining == 0 ? AppColors.success : AppColors.espresso,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              Text(
                AppFormatters.price(controller.cart.subtotal),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.espresso,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Delivery charges calculated at checkout.',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: controller.goToCheckout,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Proceed to Checkout'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: controller.goToHome,
              child: const Text('Continue Shopping'),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/common/widgets/announcement_bar_widget.dart';
import '../../../../core/common/widgets/bakery_chatbot_widget.dart';
import '../../../../core/common/widgets/purchase_popup_widget.dart';
import '../../../../core/common/widgets/store_footer_widget.dart';
import '../../../../core/common/widgets/store_header_widget.dart';
import '../../../../core/common/widgets/whatsapp_fab_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../controller/home_controller.dart';
import '../widgets/category_grid_section.dart';
import '../widgets/custom_cake_promo_section.dart';
import '../widgets/customer_reviews_section.dart';
import '../widgets/hero_banner_widget.dart';
import '../widgets/mobile_nav_drawer.dart';
import '../widgets/occasion_section.dart';
import '../widgets/products_section_widget.dart';

/// Butter Base Home Page — UI composition only (rules/ARCHITECTURE.md).
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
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
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.butterGold),
          );
        }

        final announcement = controller.announcement.value;
        final hero = controller.hero.value;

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
                  child: SingleChildScrollView(
                    controller: controller.scrollController,
                    child: Column(
                      children: [
                        if (hero != null)
                          HeroBannerWidget(
                            hero: hero,
                            onShopTap: controller.scrollToNewArrivals,
                            onCustomCakeTap: controller.goToCustomCake,
                          ),
                        Container(
                          key: controller.newArrivalsKey,
                          child: ProductsSectionWidget(
                            eyebrow: '✦  Fresh from the oven',
                            title: 'New',
                            italicAccent: 'Arrivals.',
                            subtitle:
                                'Handcrafted daily in small batches with real butter, rich cocoa, and soft frosted swirls.',
                            products: controller.newArrivals.toList(),
                            onProductTap: controller.goToProduct,
                            onAddToCart: controller.addToCart,
                            footnote: 'Baked fresh. Delivered sweet.',
                          ),
                        ),
                        CategoryGridSection(
                          categories: controller.categories.toList(),
                          onCategoryTap: controller.goToCategory,
                        ),
                        const OccasionSection(),
                        CustomCakePromoSection(
                          onDesignTap: controller.goToCustomCake,
                          onWhatsAppTap: controller.openWhatsAppCustomCake,
                        ),
                        ProductsSectionWidget(
                          eyebrow: 'Customer Favourites',
                          title: 'Bestsellers',
                          subtitle:
                              'Our most-loved boxes of cupcakes, brownies, cookies, cakes & chilled desserts.',
                          products: controller.featuredProducts.toList(),
                          onProductTap: controller.goToProduct,
                          onAddToCart: controller.addToCart,
                        ),
                        CustomerReviewsSection(
                          reviews: controller.reviews.toList(),
                        ),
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

            // Bottom-left recent purchase toast
            Positioned(
              left: 16,
              bottom: 18,
              child: Obx(() {
                final item = controller.currentPopup.value;
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: item == null
                      ? const SizedBox.shrink()
                      : PurchasePopupWidget(
                          key: ValueKey(item.productSlug + item.firstName),
                          item: item,
                          onTap: () =>
                              controller.goToProductSlug(item.productSlug),
                          onDismiss: controller.dismissPopup,
                        ),
                );
              }),
            ),

            // Bottom-right WhatsApp + Butter Bot floating controls
            const Positioned(
              right: 18,
              bottom: 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  BakeryChatbotWidget(),
                  SizedBox(height: 10),
                  WhatsAppFabWidget(),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';

import 'product_search_delegate.dart';
import '../main_app_controller/wishlist_controller.dart';
import '../../routes/app_pages.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/category_model.dart';
import '../../utils/responsive_layout.dart';
import '../main_app_controller/cart_controller.dart';

/// Sticky storefront header with Butter Base logo, category nav, and reactive cart badge.
class StoreHeaderWidget extends StatelessWidget {
  const StoreHeaderWidget({
    super.key,
    required this.categories,
    required this.onHomeTap,
    required this.onCategoryTap,
    required this.onCustomCakeTap,
    required this.onCartTap,
    required this.onMenuTap,
  });

  final List<CategoryModel> categories;
  final VoidCallback onHomeTap;
  final ValueChanged<CategoryModel> onCategoryTap;
  final VoidCallback onCustomCakeTap;
  final VoidCallback onCartTap;
  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final cartController = Get.find<CartController>();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 32 : 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Left: mobile hamburger or quick tagline
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: isDesktop
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.phone_in_talk_rounded,
                                    size: 16,
                                    color: AppColors.cocoa,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    AppConstants.phoneDisplay,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              )
                            : IconButton(
                                onPressed: onMenuTap,
                                icon: const Icon(
                                  Iconsax.menu_1_copy,
                                  color: AppColors.cocoa,
                                ),
                                tooltip: 'Open menu',
                              ),
                      ),
                    ),

                    // Center: Official Butter Base Logo + Wordmark
                    InkWell(
                      onTap: onHomeTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipOval(
                              child: Image.asset(
                                'assets/logo/butter_base_logo.png',
                                width: isDesktop ? 48 : 40,
                                height: isDesktop ? 48 : 40,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppConstants.brandName,
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: isDesktop ? 23 : 19,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.espresso,
                                    height: 1.05,
                                  ),
                                ),
                                Text(
                                  AppConstants.brandTagline.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: isDesktop ? 9.5 : 8.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.8,
                                    color: AppColors.strawberry,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Right: Custom Cake pill (desktop) + Cart badge
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isDesktop) ...[
                              TextButton.icon(
                                onPressed: onCustomCakeTap,
                                style: TextButton.styleFrom(
                                  backgroundColor: AppColors.butterTint,
                                  foregroundColor: AppColors.espresso,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  shape: const StadiumBorder(
                                    side: BorderSide(
                                      color: AppColors.butterYellow,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.cake_outlined,
                                  size: 16,
                                  color: AppColors.cocoa,
                                ),
                                label: const Text(
                                  'Custom Cake',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            IconButton(
                              tooltip: 'Search',
                              onPressed: () =>
                                  ProductSearchDelegate.open(context),
                              icon: const Icon(
                                Iconsax.search_normal_1_copy,
                                color: AppColors.espresso,
                                size: 22,
                              ),
                            ),
                            // Mobile reaches the wishlist from the drawer (saves header space).
                            if (isDesktop)
                            Obx(() {
                              final n = Get.find<WishlistController>().count;
                              return IconButton(
                                tooltip: 'Wishlist',
                                onPressed: () =>
                                    Get.toNamed(AppRoutes.wishlist),
                                icon: Badge(
                                  isLabelVisible: n > 0,
                                  label: Text('$n'),
                                  backgroundColor: AppColors.strawberry,
                                  child: const Icon(
                                    Icons.favorite_border_rounded,
                                    color: AppColors.espresso,
                                    size: 23,
                                  ),
                                ),
                              );
                            }),
                            Obx(() {
                              final count = cartController.totalCount;
                              return InkWell(
                                onTap: onCartTap,
                                borderRadius: BorderRadius.circular(24),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      const Icon(
                                        Iconsax.shopping_bag_copy,
                                        color: AppColors.espresso,
                                        size: 24,
                                      ),
                                      if (count > 0)
                                        Positioned(
                                          right: -6,
                                          top: -5,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5.5,
                                              vertical: 2,
                                            ),
                                            decoration: const BoxDecoration(
                                              color: AppColors.cherryRed,
                                              shape: BoxShape.circle,
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 18,
                                              minHeight: 18,
                                            ),
                                            child: Text(
                                              '$count',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Desktop Category Navigation Row
          if (isDesktop && categories.isNotEmpty)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.surfaceCream)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 30,
                children: categories
                    .map(
                      (cat) => InkWell(
                        onTap: () => onCategoryTap(cat),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            cat.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.0,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

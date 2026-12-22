import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/common/main_app_controller/wishlist_controller.dart';
import '../../../core/common/widgets/product_grid.dart';
import '../../../core/common/widgets/store_page_shell.dart';
import '../../../core/constants/app_colors.dart';

class WishlistPageController extends StoreShellController {}

/// `/wishlist` — products the customer saved (stored in this browser).
class WishlistView extends GetView<WishlistPageController> {
  const WishlistView({super.key});

  @override
  Widget build(BuildContext context) {
    final wl = Get.find<WishlistController>();
    return StorePageShell(
      controller: controller,
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Wishlist',
              style: GoogleFonts.playfairDisplay(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Saved on this device — come back anytime.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            if (wl.items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.favorite_border_rounded,
                        size: 48,
                        color: AppColors.strawberry,
                      ),
                      const SizedBox(height: 12),
                      const Text('No saved treats yet.'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.goToHome,
                        child: const Text('Browse the menu'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ProductGrid(products: wl.items.toList()),
          ],
        ),
      ),
    );
  }
}

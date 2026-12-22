import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/category_model.dart';

/// Mobile / tablet slide-out drawer menu matching shopify-custom.
class MobileNavDrawer extends StatelessWidget {
  const MobileNavDrawer({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    required this.onCustomCakeTap,
    required this.onCartTap,
  });

  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onCategoryTap;
  final VoidCallback onCustomCakeTap;
  final VoidCallback onCartTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/logo/butter_base_logo.png',
                      width: 42,
                      height: 42,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppConstants.brandName,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.espresso,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                'MENU',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: [
                    ...categories.map(
                      (cat) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          cat.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.espresso,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          onCategoryTap(cat);
                        },
                      ),
                    ),
                    const Divider(height: 24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.cake_outlined,
                        color: AppColors.strawberry,
                      ),
                      title: const Text(
                        'Customize a Cake',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.espresso,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        onCustomCakeTap();
                      },
                    ),
                    for (final link in const [
                      (Icons.favorite_border_rounded, 'Wishlist', '/wishlist'),
                      (Icons.celebration_outlined, 'Shop by Occasion', '/occasions/birthday'),
                      (Icons.business_center_outlined, 'Corporate & Bulk Orders', '/corporate'),
                    ])
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(link.$1, color: AppColors.cocoa),
                        title: Text(
                          link.$2,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.espresso,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          Get.toNamed(link.$3);
                        },
                      ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.shopping_bag_outlined,
                        color: AppColors.cocoa,
                      ),
                      title: const Text(
                        'Shopping Bag',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.espresso,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        onCartTap();
                      },
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.butterTint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.butterYellow),
                ),
                child: const Text(
                  'Call / WhatsApp: ${AppConstants.phoneDisplay}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.espresso,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

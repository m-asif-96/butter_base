import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/category_model.dart';
import '../../routes/app_pages.dart';
import '../../utils/responsive_layout.dart';

/// Dark espresso footer matching shopify-custom structure & Butter Base identity.
class StoreFooterWidget extends StatelessWidget {
  const StoreFooterWidget({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    required this.onCustomCakeTap,
    required this.onCartTap,
    required this.onBackToTop,
  });

  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onCategoryTap;
  final VoidCallback onCustomCakeTap;
  final VoidCallback onCartTap;
  final VoidCallback onBackToTop;

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Container(
      width: double.infinity,
      color: AppColors.espresso,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 20,
              vertical: 48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 48,
                  runSpacing: 32,
                  children: [
                    // Brand Story Column
                    SizedBox(
                      width: isDesktop ? 340 : double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ClipOval(
                                child: Image.asset(
                                  'assets/logo/butter_base_logo.png',
                                  width: 52,
                                  height: 52,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppConstants.brandName,
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.butterYellow,
                                    ),
                                  ),
                                  Text(
                                    AppConstants.brandTagline.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 1.6,
                                      color: AppColors.biscuit,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            AppConstants.footerStoryTitle,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textOnDark,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            AppConstants.footerStoryBody,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.55,
                              color: AppColors.biscuit,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            children: [
                              _socialPill(
                                label: 'WhatsApp',
                                icon: Icons.chat_rounded,
                                onTap: () =>
                                    _openUrl(AppConstants.whatsappUrl()),
                              ),
                              _socialPill(
                                label: AppConstants.instagramHandle,
                                icon: Icons.camera_alt_outlined,
                                onTap: () =>
                                    _openUrl(AppConstants.instagramUrl),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Categories
                    SizedBox(
                      width: 180,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _columnTitle('THE MENU'),
                          const SizedBox(height: 14),
                          ...categories.map(
                            (cat) => _footerLink(
                              cat.name,
                              () => onCategoryTap(cat),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Quick Links
                    SizedBox(
                      width: 180,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _columnTitle('YOUR BUTTER BASE'),
                          const SizedBox(height: 14),
                          _footerLink('Customize a Cake', onCustomCakeTap),
                          _footerLink('Shopping Bag', onCartTap),
                          _footerLink('Wishlist', () => Get.toNamed('/wishlist')),
                          _footerLink('Corporate & Bulk Orders',
                              () => Get.toNamed('/corporate')),
                          _footerLink(
                            'Order on WhatsApp',
                            () => _openUrl(AppConstants.whatsappUrl()),
                          ),
                          _footerLink(
                            'Follow on Instagram',
                            () => _openUrl(AppConstants.instagramUrl),
                          ),
                        ],
                      ),
                    ),

                    // Contact Box
                    SizedBox(
                      width: 240,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cocoa,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.butterYellow.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '✦',
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColors.butterYellow,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Call or WhatsApp\nto order fresh',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 18,
                                color: AppColors.textOnDark,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppConstants.phoneDisplay,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.butterYellow,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Cash on Delivery & custom orders welcome daily.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.biscuit,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                const Divider(color: Color(0xFF4A3122)),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text(
                      '© ${DateTime.now().year} ${AppConstants.brandName}. All rights reserved.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.biscuit,
                      ),
                    ),
                    const Text(
                      'Cupcakes  •  Brownies  •  Cakes  •  Cookies  •  Desserts',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: onBackToTop,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.butterYellow,
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                      label: const Text(
                        'Back to top',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Get.toNamed(AppRoutes.admin),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                      ),
                      child: const Text(
                        'Admin',
                        style: TextStyle(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _columnTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        color: AppColors.butterYellow,
      ),
    );
  }

  Widget _footerLink(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Text(
          '$label  ↗',
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textOnDark,
          ),
        ),
      ),
    );
  }

  Widget _socialPill({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textOnDark,
        side: const BorderSide(color: Color(0xFF6A4E3E)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      icon: Icon(icon, size: 15, color: AppColors.butterYellow),
      label: Text(label, style: const TextStyle(fontSize: 12.5)),
    );
  }
}

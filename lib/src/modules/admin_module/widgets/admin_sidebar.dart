import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../controller/admin_controller.dart';

/// Dark espresso sidebar matching shopify-custom admin.blade.php, branded for Butter Base.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.activeTab,
    required this.onSelectTab,
    required this.onViewStorefront,
    this.closeOnTap = false,
  });

  final AdminTab activeTab;
  final ValueChanged<AdminTab> onSelectTab;
  final VoidCallback onViewStorefront;
  final bool closeOnTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 248,
      child: Material(
        color: AppColors.espresso,
        child: SafeArea(
          child: Column(
            children: [
              // Brand header
              Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFF4A3122))),
                ),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/logo/butter_base_logo.png',
                        width: 38,
                        height: 38,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Butter Base',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.playfairDisplay(
                              color: AppColors.butterYellow,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            'ADMIN PANEL',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.biscuit,
                              fontSize: 10,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Navigation items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Text(
                      'MANAGE',
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  _item(context, AdminTab.dashboard, 'Dashboard',
                      Icons.grid_view_rounded),
                  _item(context, AdminTab.products, 'Products',
                      Icons.inventory_2_outlined),
                  _item(context, AdminTab.categories, 'Categories',
                      Icons.category_outlined),
                  _item(context, AdminTab.orders, 'Orders',
                      Icons.shopping_bag_outlined),
                  _item(context, AdminTab.inquiries, 'Corporate Inquiries',
                      Icons.business_center_outlined),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 18, 12, 8),
                    child: Text(
                      'STOREFRONT',
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  _item(context, AdminTab.announcements, 'Announcement Bar',
                      Icons.campaign_outlined),
                  _item(context, AdminTab.hero, 'Homepage Banner',
                      Icons.photo_size_select_actual_outlined),
                ],
              ),
            ),

            // Footer: View Storefront
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFF4A3122))),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(
                    Icons.open_in_new_rounded,
                    color: AppColors.butterYellow,
                    size: 20,
                  ),
                  title: const Text(
                    'View Storefront',
                    style: TextStyle(
                      color: AppColors.textOnDark,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    if (closeOnTap) Navigator.of(context).pop();
                    onViewStorefront();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    AdminTab tab,
    String label,
    IconData icon,
  ) {
    final active = activeTab == tab;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? AppColors.butterYellow : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          dense: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: Icon(
            icon,
            size: 20,
            color: active ? AppColors.espresso : AppColors.biscuit,
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppColors.espresso : AppColors.textOnDark,
            ),
          ),
          onTap: () {
            if (closeOnTap) Navigator.of(context).pop();
            onSelectTab(tab);
          },
        ),
      ),
    );
  }
}

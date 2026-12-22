import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/firebase/admin_auth_service.dart';
import '../../../core/utils/responsive_layout.dart';
import '../controller/admin_controller.dart';
import '../widgets/admin_categories_tab.dart';
import '../widgets/admin_dashboard_tab.dart';
import '../widgets/admin_inquiries_tab.dart';
import '../widgets/admin_orders_tab.dart';
import '../widgets/admin_products_tab.dart';
import '../widgets/admin_settings_tabs.dart';
import '../widgets/admin_sidebar.dart';

/// Butter Base Admin Panel Shell (`/admin`) — UI composition only.
class AdminView extends GetView<AdminController> {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: isDesktop
          ? null
          : Obx(
              () => Drawer(
                child: AdminSidebar(
                  activeTab: controller.activeTab.value,
                  onSelectTab: controller.selectTab,
                  onViewStorefront: controller.viewStorefront,
                  closeOnTap: true,
                ),
              ),
            ),
      body: Obx(() {
        return Row(
          children: [
            if (isDesktop)
              AdminSidebar(
                activeTab: controller.activeTab.value,
                onSelectTab: controller.selectTab,
                onViewStorefront: controller.viewStorefront,
              ),
            Expanded(
              child: Column(
                children: [
                  // Topbar
                  Container(
                    height: 70,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 28 : 16,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        bottom: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (!isDesktop) ...[
                          IconButton(
                            onPressed: controller.openDrawer,
                            icon: const Icon(Icons.menu_rounded),
                          ),
                          const SizedBox(width: 6),
                        ],
                        if (controller.newOrderCount.value > 0) ...[
                          ActionChip(
                            avatar: const Icon(Icons.notifications_active_rounded,
                                size: 16, color: Colors.white),
                            backgroundColor: AppColors.strawberry,
                            label: Text(
                              '${controller.newOrderCount.value} new',
                              style: const TextStyle(color: Colors.white),
                            ),
                            onPressed: () =>
                                controller.selectTab(AdminTab.orders),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Text(
                          controller.activeTitle,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.espresso,
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: controller.viewStorefront,
                          icon: const Icon(Icons.storefront_outlined, size: 17),
                          label: Text(isDesktop ? 'Storefront' : 'Store'),
                        ),
                        if (Get.isRegistered<AdminAuthService>()) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Sign out',
                            onPressed: () =>
                                Get.find<AdminAuthService>().signOut(),
                            icon: const Icon(Icons.logout_rounded),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Body content
                  Expanded(
                    child: controller.isLoading.value
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.butterGold,
                            ),
                          )
                        : SingleChildScrollView(
                            padding: EdgeInsets.all(isDesktop ? 28 : 16),
                            child: _buildActiveTab(),
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildActiveTab() {
    switch (controller.activeTab.value) {
      case AdminTab.dashboard:
        return AdminDashboardTab(controller: controller);
      case AdminTab.products:
        return AdminProductsTab(controller: controller);
      case AdminTab.categories:
        return AdminCategoriesTab(controller: controller);
      case AdminTab.orders:
        return AdminOrdersTab(controller: controller);
      case AdminTab.inquiries:
        return AdminInquiriesTab(controller: controller);
      case AdminTab.announcements:
        return AdminAnnouncementsTab(controller: controller);
      case AdminTab.hero:
        return AdminHeroTab(controller: controller);
    }
  }
}

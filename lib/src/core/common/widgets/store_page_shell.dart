import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../modules/storefront_module/home_module/widgets/mobile_nav_drawer.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/category_model.dart';
import '../../models/storefront_models.dart';
import '../../routes/app_pages.dart';
import '../../services/api_client/repository/i_api_repository.dart';
import '../../utils/responsive_layout.dart';
import 'announcement_bar_widget.dart';
import 'store_footer_widget.dart';
import 'store_header_widget.dart';

/// Shared state for simple storefront pages: announcement, nav categories,
/// scroll + drawer handling, and standard navigation.
class StoreShellController extends GetxController {
  final IApiRepository api = Get.find<IApiRepository>();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final scrollController = ScrollController();
  final announcement = Rxn<AnnouncementModel>();
  final categories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadShell();
  }

  Future<void> _loadShell() async {
    try {
      final results = await Future.wait([
        api.getAnnouncement(),
        api.getCategories(),
      ]);
      announcement.value = results[0] as AnnouncementModel;
      categories.assignAll(results[1] as List<CategoryModel>);
    } catch (_) {}
  }

  void openMenu() => scaffoldKey.currentState?.openDrawer();

  void scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void goToHome() => Get.offAllNamed(AppRoutes.home);
  void goToCategory(CategoryModel c) =>
      Get.toNamed('${AppRoutes.category}/${c.slug}', arguments: c);
  void goToCustomCake() => Get.toNamed(AppRoutes.customCake);
  void goToCart() => Get.toNamed(AppRoutes.cart);

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}

/// Header + scrollable centred content + footer, used by newer pages.
class StorePageShell extends StatelessWidget {
  const StorePageShell({
    super.key,
    required this.controller,
    required this.child,
  });

  final StoreShellController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = ResponsiveLayout.horizontalPadding(width);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final c = controller;

    return Scaffold(
      key: c.scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Obx(
        () => MobileNavDrawer(
          categories: c.categories.toList(),
          onCategoryTap: c.goToCategory,
          onCustomCakeTap: c.goToCustomCake,
          onCartTap: c.goToCart,
        ),
      ),
      body: Obx(() {
        final announcement = c.announcement.value;
        return Column(
          children: [
            if (announcement != null)
              AnnouncementBarWidget(announcement: announcement),
            StoreHeaderWidget(
              categories: c.categories.toList(),
              onHomeTap: c.goToHome,
              onCategoryTap: c.goToCategory,
              onCustomCakeTap: c.goToCustomCake,
              onCartTap: c.goToCart,
              onMenuTap: c.openMenu,
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: c.scrollController,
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
                          child: child,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    StoreFooterWidget(
                      categories: c.categories.toList(),
                      onCategoryTap: c.goToCategory,
                      onCustomCakeTap: c.goToCustomCake,
                      onCartTap: c.goToCart,
                      onBackToTop: c.scrollToTop,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/delivery_zones.dart';

import '../../../../core/common/main_app_controller/cart_controller.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';

/// Controller for `/cart` view — delegates reactive cart storage to permanent CartController.
class CartPageController extends GetxController {
  final IApiRepository _api = Get.find<IApiRepository>();
  final CartController cart = Get.find<CartController>();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final scrollController = ScrollController();

  final isLoading = true.obs;
  final announcement = Rxn<AnnouncementModel>();
  final categories = <CategoryModel>[].obs;

  double get freeDeliveryThreshold => DeliveryZones.freeDeliveryThreshold;
  double get remainingForFreeDelivery =>
      (freeDeliveryThreshold - cart.subtotal).clamp(0, freeDeliveryThreshold);

  @override
  void onInit() {
    super.onInit();
    _loadShell();
  }

  Future<void> _loadShell() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _api.getAnnouncement(),
        _api.getCategories(),
      ]);
      announcement.value = results[0] as AnnouncementModel;
      categories.assignAll(results[1] as List<CategoryModel>);
    } finally {
      isLoading.value = false;
    }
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

  void goToCategory(CategoryModel category) =>
      Get.toNamed('${AppRoutes.category}/${category.slug}', arguments: category);

  void goToProductSlug(String slug) {
    if (slug == 'custom-cake-order') {
      Get.toNamed(AppRoutes.customCake);
    } else {
      Get.toNamed('${AppRoutes.product}/$slug');
    }
  }

  void goToCustomCake() => Get.toNamed(AppRoutes.customCake);

  void goToCheckout() => Get.toNamed(AppRoutes.checkout);

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}

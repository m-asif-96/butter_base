import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/common/main_app_controller/cart_controller.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/product_model.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';

/// State, navigation, and data orchestration for the Butter Base Home page.
class HomeController extends GetxController {
  final IApiRepository _api = Get.find<IApiRepository>();
  final CartController _cart = Get.find<CartController>();

  final scrollController = ScrollController();
  final newArrivalsKey = GlobalKey();
  final scaffoldKey = GlobalKey<ScaffoldState>();

  final isLoading = true.obs;
  final announcement = Rxn<AnnouncementModel>();
  final hero = Rxn<HeroSettingModel>();
  final categories = <CategoryModel>[].obs;
  final newArrivals = <ProductModel>[].obs;
  final featuredProducts = <ProductModel>[].obs;
  final reviews = <CustomerReviewModel>[].obs;

  // Recent purchase toast cycling
  final recentPurchases = <RecentPurchaseModel>[].obs;
  final currentPopup = Rxn<RecentPurchaseModel>();
  final popupDismissed = false.obs;
  int _popupIndex = 0;
  Timer? _popupTimer;

  @override
  void onInit() {
    super.onInit();
    loadHome();
  }

  Future<void> loadHome() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _api.getAnnouncement(),
        _api.getHeroSettings(),
        _api.getCategories(),
        _api.getNewArrivals(limit: 4),
        _api.getFeaturedProducts(limit: 8),
        // Optional sections: a failure here must never blank the whole page.
        _api.getReviews().catchError((_) => <CustomerReviewModel>[]),
        _api
            .getRecentPurchases()
            .catchError((_) => <RecentPurchaseModel>[]),
      ]);

      announcement.value = results[0] as AnnouncementModel;
      hero.value = results[1] as HeroSettingModel;
      categories.assignAll(results[2] as List<CategoryModel>);
      newArrivals.assignAll(results[3] as List<ProductModel>);
      featuredProducts.assignAll(results[4] as List<ProductModel>);
      reviews.assignAll(results[5] as List<CustomerReviewModel>);
      recentPurchases.assignAll(results[6] as List<RecentPurchaseModel>);

      _startPurchasePopupLoop();
    } finally {
      isLoading.value = false;
    }
  }

  void _startPurchasePopupLoop() {
    if (recentPurchases.isEmpty || popupDismissed.value) return;
    _popupTimer?.cancel();
    _popupTimer = Timer(const Duration(seconds: 4), _showNextPopup);
  }

  void _showNextPopup() {
    if (popupDismissed.value || recentPurchases.isEmpty) return;
    currentPopup.value = recentPurchases[_popupIndex % recentPurchases.length];
    _popupIndex++;
    _popupTimer = Timer(const Duration(seconds: 6), () {
      currentPopup.value = null;
      _popupTimer = Timer(const Duration(seconds: 8), _showNextPopup);
    });
  }

  void dismissPopup() {
    popupDismissed.value = true;
    currentPopup.value = null;
    _popupTimer?.cancel();
  }

  void openMenu() => scaffoldKey.currentState?.openDrawer();

  void scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void scrollToNewArrivals() {
    final ctx = newArrivalsKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void addToCart(ProductModel product) => _cart.addItem(product);

  void goToHome() {
    scrollToTop();
  }

  void goToCategory(CategoryModel category) {
    Get.toNamed('${AppRoutes.category}/${category.slug}', arguments: category);
  }

  void goToProduct(ProductModel product) {
    Get.toNamed('${AppRoutes.product}/${product.slug}', arguments: product);
  }

  void goToProductSlug(String slug) {
    Get.toNamed('${AppRoutes.product}/$slug');
  }

  void goToCustomCake() {
    Get.toNamed(AppRoutes.customCake);
  }

  void goToCart() {
    Get.toNamed(AppRoutes.cart);
  }

  Future<void> openWhatsAppCustomCake() async {
    final uri = Uri.parse(
      AppConstants.whatsappUrl(
        'Hi Butter Base! I want to inquire about a custom cake order.',
      ),
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void onClose() {
    _popupTimer?.cancel();
    scrollController.dispose();
    super.onClose();
  }
}

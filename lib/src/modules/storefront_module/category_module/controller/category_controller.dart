import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/common/main_app_controller/cart_controller.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/product_model.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';

/// State & business logic for the Butter Base Category page.
class CategoryController extends GetxController {
  final IApiRepository _api = Get.find<IApiRepository>();
  final CartController _cart = Get.find<CartController>();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final scrollController = ScrollController();
  final searchController = TextEditingController();

  final isLoading = true.obs;
  final announcement = Rxn<AnnouncementModel>();
  final categories = <CategoryModel>[].obs;
  final currentCategory = Rxn<CategoryModel>();
  final products = <ProductModel>[].obs;

  final sortBy = 'newest'.obs;
  final searchQuery = ''.obs;
  final activeSlug = ''.obs;

  List<ProductModel> get visibleProducts {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return products.toList();
    return products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    final initialArg = Get.arguments;
    if (initialArg is CategoryModel) {
      currentCategory.value = initialArg;
      activeSlug.value = initialArg.slug;
    } else {
      activeSlug.value = Get.parameters['slug'] ?? 'cupcakes';
    }
    loadCategory(activeSlug.value);
  }

  Future<void> loadCategory(String slug) async {
    isLoading.value = true;
    activeSlug.value = slug;
    try {
      final results = await Future.wait([
        _api.getAnnouncement(),
        _api.getCategories(),
        _api.getProductsByCategory(slug, sort: sortBy.value),
      ]);

      announcement.value = results[0] as AnnouncementModel;
      final allCats = results[1] as List<CategoryModel>;
      categories.assignAll(allCats);

      CategoryModel? matched;
      for (final c in allCats) {
        if (c.slug == slug) {
          matched = c;
          break;
        }
      }
      currentCategory.value = matched;
      products.assignAll(results[2] as List<ProductModel>);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeSort(String? newSort) async {
    if (newSort == null || newSort == sortBy.value) return;
    sortBy.value = newSort;
    final list = await _api.getProductsByCategory(
      activeSlug.value,
      sort: sortBy.value,
    );
    products.assignAll(list);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void selectCategory(CategoryModel category) {
    if (category.slug == activeSlug.value) return;
    searchController.clear();
    searchQuery.value = '';
    loadCategory(category.slug);
    scrollToTop();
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

  void addToCart(ProductModel product) => _cart.addItem(product);

  void goToHome() => Get.offAllNamed(AppRoutes.home);

  void goToProduct(ProductModel product) =>
      Get.toNamed('${AppRoutes.product}/${product.slug}', arguments: product);

  void goToCustomCake() => Get.toNamed(AppRoutes.customCake);

  void goToCart() => Get.toNamed(AppRoutes.cart);

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/common/main_app_controller/cart_controller.dart';
import '../../../../core/common/main_app_controller/wishlist_controller.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/product_model.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';

/// State & business logic for the Butter Base Product Detail page.
class ProductDetailController extends GetxController {
  final IApiRepository _api = Get.find<IApiRepository>();
  final CartController _cart = Get.find<CartController>();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final scrollController = ScrollController();
  final noteController = TextEditingController();
  final cakeMessageController = TextEditingController();

  final selectedVariant = Rxn<ProductVariant>();
  final selectedFlavour = RxnString();

  final isLoading = true.obs;
  final announcement = Rxn<AnnouncementModel>();
  final categories = <CategoryModel>[].obs;
  final product = Rxn<ProductModel>();
  final relatedProducts = <ProductModel>[].obs;

  /// "Frequently bought together" (admin pairs, else add-ons), one-tap items only.
  final frequentlyBought = <ProductModel>[].obs;
  final fbtSelected = <String>{}.obs;

  final activeImageIndex = 0.obs;
  final quantity = 1.obs;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is ProductModel) {
      loadProduct(arg.slug, initialProduct: arg);
    } else {
      loadProduct(Get.parameters['slug'] ?? '');
    }
  }

  Future<void> loadProduct(String slug, {ProductModel? initialProduct}) async {
    isLoading.value = true;
    activeImageIndex.value = 0;
    quantity.value = 1;
    noteController.clear();
    try {
      final results = await Future.wait([
        _api.getAnnouncement(),
        _api.getCategories(),
        initialProduct != null
            ? Future.value(initialProduct)
            : _api.getProductBySlug(slug),
      ]);

      announcement.value = results[0] as AnnouncementModel;
      categories.assignAll(results[1] as List<CategoryModel>);
      final loaded = results[2] as ProductModel?;
      product.value = loaded;
      selectedVariant.value =
          (loaded?.variants.isNotEmpty ?? false) ? loaded!.variants.first : null;
      selectedFlavour.value =
          (loaded?.flavours.isNotEmpty ?? false) ? loaded!.flavours.first : null;
      cakeMessageController.clear();

      if (loaded != null) {
        final rel = await _api.getRelatedProducts(loaded, limit: 4);
        relatedProducts.assignAll(rel);
        await _loadFrequentlyBought(loaded);
      } else {
        relatedProducts.clear();
        frequentlyBought.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectVariant(ProductVariant v) => selectedVariant.value = v;
  void selectFlavour(String f) => selectedFlavour.value = f;

  /// Price of the currently selected size (or the product price).
  double get currentPrice =>
      selectedVariant.value?.effectivePrice ?? product.value?.effectivePrice ?? 0;
  double? get currentComparePrice {
    final v = selectedVariant.value;
    if (v != null) return v.isOnSale ? v.price : null;
    final p = product.value;
    return (p != null && p.isOnSale) ? p.price : null;
  }

  Future<void> _loadFrequentlyBought(ProductModel p) async {
    try {
      var list = p.pairedProductIds.isNotEmpty
          ? await _api.getProductsByIds(p.pairedProductIds)
          : <ProductModel>[];
      if (list.isEmpty && p.categorySlug != AppConstants.addOnsCategorySlug) {
        list = await _api.getProductsByCategory(AppConstants.addOnsCategorySlug);
      }
      list = list
          .where((x) => x.id != p.id && x.inStock && !x.hasVariants)
          .take(3)
          .toList();
      frequentlyBought.assignAll(list);
      fbtSelected
        ..clear()
        ..addAll(list.map((x) => x.id));
    } catch (_) {
      frequentlyBought.clear();
    }
  }

  void toggleFbt(String id) =>
      fbtSelected.contains(id) ? fbtSelected.remove(id) : fbtSelected.add(id);

  double get fbtTotal => frequentlyBought
      .where((x) => fbtSelected.contains(x.id))
      .fold(0, (s, x) => s + x.effectivePrice);

  void addFbtToCart() {
    for (final x in frequentlyBought.where((x) => fbtSelected.contains(x.id))) {
      _cart.addItem(x);
    }
  }

  void toggleWishlist() {
    final p = product.value;
    if (p != null) Get.find<WishlistController>().toggle(p);
  }

  void selectImage(int index) => activeImageIndex.value = index;

  void incrementQty() {
    final p = product.value;
    if (p == null) return;
    if (quantity.value < p.stock) {
      quantity.value++;
    }
  }

  void decrementQty() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  void addToCart() {
    final p = product.value;
    if (p == null || !p.inStock) return;
    final note = noteController.text.trim();
    final message = cakeMessageController.text.trim();
    _cart.addItem(
      p,
      qty: quantity.value,
      customNote: note.isEmpty ? null : note,
      variant: selectedVariant.value,
      flavour: selectedFlavour.value,
      cakeMessage: message.isEmpty ? null : message,
    );
  }

  void addRelatedToCart(ProductModel related) => _cart.addItem(related);

  Future<void> orderOnWhatsApp() async {
    final p = product.value;
    if (p == null) return;
    final note = noteController.text.trim();
    final msg = StringBuffer(
      'Hi Butter Base! I want to order:\n'
      '• ${p.name} (Qty: ${quantity.value})\n'
      '• SKU: ${p.sku}',
    );
    if (selectedVariant.value != null) {
      msg.write('\n• Size: ${selectedVariant.value!.label}');
    }
    if (selectedFlavour.value != null) {
      msg.write('\n• Flavour: ${selectedFlavour.value}');
    }
    final cakeMsg = cakeMessageController.text.trim();
    if (cakeMsg.isNotEmpty) msg.write('\n• Message on cake: $cakeMsg');
    if (note.isNotEmpty) {
      msg.write('\n• Note/Message: $note');
    }
    final uri = Uri.parse(AppConstants.whatsappUrl(msg.toString()));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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

  void goToCategorySlug(String slug) => Get.toNamed('${AppRoutes.category}/$slug');

  void goToProduct(ProductModel nextProduct) {
    loadProduct(nextProduct.slug, initialProduct: nextProduct);
    scrollToTop();
  }

  void goToCustomCake() => Get.toNamed(AppRoutes.customCake);

  void goToCart() => Get.toNamed(AppRoutes.cart);

  @override
  void onClose() {
    scrollController.dispose();
    noteController.dispose();
    cakeMessageController.dispose();
    super.onClose();
  }
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/common/main_app_controller/cart_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/order_model.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';

/// State, validation & order placement for Butter Base Checkout (`/checkout`).
class CheckoutController extends GetxController {
  final IApiRepository _api = Get.find<IApiRepository>();
  final CartController cart = Get.find<CartController>();

  final formKey = GlobalKey<FormState>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final scrollController = ScrollController();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final deliveryNoteController = TextEditingController();

  final isLoading = true.obs;
  final isSubmitting = false.obs;
  final announcement = Rxn<AnnouncementModel>();
  final categories = <CategoryModel>[].obs;

  final paymentMethod = 'cod'.obs; // 'cod' | 'bank'
  final purchasePopupConsent = false.obs;

  double get subtotal => cart.subtotal;
  double get deliveryFee => subtotal == 0 || subtotal >= 5000 ? 0 : 250;
  double get total => subtotal + deliveryFee;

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

  void setPaymentMethod(String method) => paymentMethod.value = method;

  void togglePopupConsent(bool? value) =>
      purchasePopupConsent.value = value ?? false;

  String? validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.length < 10) {
      return 'Enter a valid phone / WhatsApp number';
    }
    return null;
  }

  String? validateOptionalEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null;
    if (!GetUtils.isEmail(v)) return 'Enter a valid email address';
    return null;
  }

  Future<void> placeOrder() async {
    if (cart.items.isEmpty) {
      Get.snackbar(
        'Empty bag',
        'Please add a treat to your bag before checking out.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.espresso,
        colorText: AppColors.textOnDark,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    if (!(formKey.currentState?.validate() ?? false)) return;

    isSubmitting.value = true;
    try {
      final now = DateTime.now();
      // Random, unguessable suffix: order pages are readable by anyone who knows the number.
      const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      final rng = Random.secure();
      final suffix =
          List.generate(8, (_) => chars[rng.nextInt(chars.length)]).join();
      final orderNumber = 'BB-${now.year}-$suffix';

      final order = OrderModel(
        orderNumber: orderNumber,
        customerName: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        city: cityController.text.trim(),
        deliveryNote: deliveryNoteController.text.trim(),
        paymentMethod: paymentMethod.value,
        purchasePopupConsent: purchasePopupConsent.value,
        items: cart.items
            .map(
              (item) => OrderItemModel(
                productId: item.product.id,
                nameSnapshot: item.product.name,
                priceSnapshot: item.product.effectivePrice,
                quantity: item.quantity,
                imageUrl: item.product.imageUrl,
                customNote: item.customNote,
              ),
            )
            .toList(),
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        createdAt: now,
      );

      final saved = await _api.placeOrder(order);
      cart.clear();
      Get.offNamed(
        '${AppRoutes.orderConfirmation}/${saved.orderNumber}',
        arguments: saved,
      );
    } finally {
      isSubmitting.value = false;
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

  void goToCustomCake() => Get.toNamed(AppRoutes.customCake);

  void goToCart() => Get.toNamed(AppRoutes.cart);

  @override
  void onClose() {
    scrollController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    deliveryNoteController.dispose();
    super.onClose();
  }
}

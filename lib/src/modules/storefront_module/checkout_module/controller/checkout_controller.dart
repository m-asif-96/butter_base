import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/common/main_app_controller/cart_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/delivery_zones.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/order_model.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';
import '../../../../core/utils/delivery_schedule.dart';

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
  final selectedCity = RxnString();
  final selectedArea = RxnString();
  final deliveryNoteController = TextEditingController();
  final giftNoteController = TextEditingController();

  final selectedDate = Rxn<DateTime>();
  final selectedSlot = RxnString();
  final scheduleError = ''.obs;

  final isLoading = true.obs;
  final isSubmitting = false.obs;
  final announcement = Rxn<AnnouncementModel>();
  final categories = <CategoryModel>[].obs;

  final paymentMethod = 'cod'.obs; // 'cod' | 'bank'
  final purchasePopupConsent = false.obs;

  double get subtotal => cart.subtotal;
  /// Zone fee for the chosen city/area (0 until an area is chosen; the
  /// summary shows "Select area" in that case).
  double get deliveryFee => DeliveryZones.feeFor(
        selectedCity.value ?? '',
        selectedArea.value ?? '',
        subtotal,
      ) ??
      0;

  bool get hasArea => selectedArea.value != null;

  List<String> get areas =>
      selectedCity.value == null ? const [] : DeliveryZones.areasFor(selectedCity.value!);

  void selectCity(String? city) {
    if (city == selectedCity.value) return;
    selectedCity.value = city;
    selectedArea.value = null;
  }

  void selectArea(String? area) => selectedArea.value = area;
  double get total => subtotal + deliveryFee;

  List<DateTime> get availableDates =>
      DeliverySchedule.availableDates(hasCustomCake: cart.hasCustomCake);

  List<DeliverySlot> get availableSlots {
    final d = selectedDate.value;
    if (d == null) return const [];
    return DeliverySchedule.slotsFor(d, hasCustomCake: cart.hasCustomCake);
  }

  void selectDate(DateTime d) {
    selectedDate.value = d;
    if (!availableSlots.any((s) => s.label == selectedSlot.value)) {
      selectedSlot.value = null;
    }
    scheduleError.value = '';
  }

  void selectSlot(String label) {
    selectedSlot.value = label;
    scheduleError.value = '';
  }

  /// Re-checks the chosen date/slot right before ordering (time may have passed).
  bool _validateSchedule() {
    final d = selectedDate.value;
    final slot = selectedSlot.value;
    if (d == null || slot == null) {
      scheduleError.value = 'Please choose a delivery date and time slot.';
      return false;
    }
    if (!availableSlots.any((s) => s.label == slot)) {
      scheduleError.value = cart.hasCustomCake
          ? 'Custom cakes need ${DeliverySchedule.customCakeLeadHours} hours notice. Please pick a later slot.'
          : 'That slot is no longer available. Please pick another.';
      selectedSlot.value = null;
      return false;
    }
    return true;
  }

  @override
  void onInit() {
    super.onInit();
    _loadShell();
    final dates = availableDates;
    if (dates.isNotEmpty) selectDate(dates.first);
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
    final formOk = formKey.currentState?.validate() ?? false;
    final scheduleOk = _validateSchedule();
    if (!formOk || !scheduleOk) return;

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
        city: selectedCity.value ?? '',
        area: selectedArea.value ?? '',
        deliveryNote: deliveryNoteController.text.trim(),
        deliveryDate: DeliverySchedule.isoDate(selectedDate.value!),
        deliverySlot: selectedSlot.value!,
        giftNote: giftNoteController.text.trim(),
        paymentMethod: paymentMethod.value,
        purchasePopupConsent: purchasePopupConsent.value,
        items: cart.items
            .map(
              (item) => OrderItemModel(
                productId: item.product.id,
                nameSnapshot: item.product.name,
                priceSnapshot: item.unitPrice,
                quantity: item.quantity,
                imageUrl: item.product.imageUrl,
                customNote: item.customNote,
                variantLabel: item.variant?.label,
                flavour: item.flavour,
                cakeMessage: item.cakeMessage,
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
    deliveryNoteController.dispose();
    giftNoteController.dispose();
    super.onClose();
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../models/storefront_models.dart';
import '../../routes/app_pages.dart';

/// Permanent global cart state shared across Home, Category, Product, Cart & Checkout.
/// The cart is saved to the browser (SharedPreferences) so a refresh keeps it.
class CartController extends GetxController {
  static const _storageKey = 'bb_cart_v1';

  final items = <CartItemModel>[].obs;

  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);

  /// True when any line is a custom cake (needs longer notice).
  bool get hasCustomCake =>
      items.any((i) => i.product.categorySlug == 'custom-cakes');

  @override
  void onInit() {
    super.onInit();
    _restore();
    ever<List<CartItemModel>>(items, (_) => _persist());
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => CartItemModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .where((i) => i.quantity > 0)
          .toList();
      if (items.isEmpty) items.assignAll(list);
    } catch (_) {
      // Corrupt or old-format data: start with an empty bag.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(items.map((i) => i.toMap()).toList()),
      );
    } catch (_) {}
  }

  void addItem(
    ProductModel product, {
    int qty = 1,
    String? customNote,
    ProductVariant? variant,
    String? flavour,
    String? cakeMessage,
  }) {
    // Quick "Add" from a card on a product that needs a size: send to its page.
    if (variant == null && product.hasVariants) {
      Get.toNamed('${AppRoutes.product}/${product.slug}', arguments: product);
      return;
    }

    final line = CartItemModel(
      product: product,
      quantity: qty,
      customNote: customNote,
      variant: variant,
      flavour: flavour,
      cakeMessage: cakeMessage,
    );
    final index = items.indexWhere((i) => i.sameLine(line));
    if (index >= 0) {
      final current = items[index];
      items[index] = current.copyWith(quantity: current.quantity + qty);
    } else {
      items.add(line);
    }
    final opts = line.optionsLabel;
    Get.snackbar(
      'Added to bag',
      '${product.name}${opts.isEmpty ? '' : ' ($opts)'} added to your cart',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      maxWidth: 420,
      backgroundColor: AppColors.espresso,
      colorText: AppColors.textOnDark,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.check_circle_rounded, color: AppColors.butterYellow),
    );
  }

  void increment(int index) {
    if (index < 0 || index >= items.length) return;
    items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
  }

  void decrement(int index) {
    if (index < 0 || index >= items.length) return;
    final current = items[index];
    if (current.quantity <= 1) {
      items.removeAt(index);
    } else {
      items[index] = current.copyWith(quantity: current.quantity - 1);
    }
  }

  void removeAt(int index) {
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
  }

  void clear() => items.clear();
}

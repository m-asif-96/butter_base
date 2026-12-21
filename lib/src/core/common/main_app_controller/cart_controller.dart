import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../models/storefront_models.dart';

/// Permanent global cart state shared across Home, Category, Product, Cart & Checkout.
class CartController extends GetxController {
  final items = <CartItemModel>[].obs;

  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);

  void addItem(ProductModel product, {int qty = 1, String? customNote}) {
    final index = items.indexWhere(
      (i) => i.product.id == product.id && i.customNote == customNote,
    );
    if (index >= 0) {
      final current = items[index];
      items[index] = current.copyWith(quantity: current.quantity + qty);
    } else {
      items.add(
        CartItemModel(product: product, quantity: qty, customNote: customNote),
      );
    }
    Get.snackbar(
      'Added to bag',
      '${product.name} added to your cart',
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

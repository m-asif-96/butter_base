import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/app_colors.dart';
import '../../models/product_model.dart';

/// Saved-for-later products, kept in the browser (no account needed).
class WishlistController extends GetxController {
  static const _storageKey = 'bb_wishlist_v1';

  final items = <ProductModel>[].obs;

  int get count => items.length;

  bool contains(String productId) => items.any((p) => p.id == productId);

  @override
  void onInit() {
    super.onInit();
    _restore();
    ever<List<ProductModel>>(items, (_) => _persist());
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => ProductModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (items.isEmpty) items.assignAll(list);
    } catch (_) {}
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(items.map((p) => p.toMap()).toList()),
      );
    } catch (_) {}
  }

  void toggle(ProductModel product) {
    final i = items.indexWhere((p) => p.id == product.id);
    final added = i < 0;
    if (added) {
      items.add(product);
    } else {
      items.removeAt(i);
    }
    Get.closeCurrentSnackbar();
    Get.snackbar(
      added ? 'Saved to wishlist' : 'Removed from wishlist',
      product.name,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      maxWidth: 420,
      backgroundColor: AppColors.espresso,
      colorText: AppColors.textOnDark,
      duration: const Duration(seconds: 2),
      icon: Icon(
        added ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: AppColors.strawberry,
      ),
    );
  }

  void remove(String productId) => items.removeWhere((p) => p.id == productId);
}

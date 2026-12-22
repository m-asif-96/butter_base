import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/product_model.dart';
import '../../services/api_client/repository/i_api_repository.dart';
import '../../utils/formatters.dart';
import '../main_app_controller/cart_controller.dart';
import 'bakery_image.dart';

/// "Add a little extra" — one-tap add-ons (candles, cards, balloons…) taken
/// from the products in the `add-ons` category. Hidden when there are none.
class AddOnsStrip extends StatefulWidget {
  const AddOnsStrip({super.key});

  @override
  State<AddOnsStrip> createState() => _AddOnsStripState();
}

class _AddOnsStripState extends State<AddOnsStrip> {
  static List<ProductModel>? _cache;
  late Future<List<ProductModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _cache != null
        ? Future.value(_cache)
        : Get.find<IApiRepository>()
            .getProductsByCategory(AppConstants.addOnsCategorySlug)
            .then((list) => _cache =
                list.where((p) => p.inStock && !p.hasVariants).toList())
            .catchError((_) => <ProductModel>[]);
  }

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return FutureBuilder<List<ProductModel>>(
      future: _future,
      builder: (context, snap) {
        final addOns = snap.data ?? const <ProductModel>[];
        if (addOns.isEmpty) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(top: 20),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add a little extra',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Candles, cards & more — delivered with your order.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 178,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: addOns.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final p = addOns[i];
                    return SizedBox(
                      width: 128,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: BakeryImage(
                              source: p.imageUrl,
                              width: 128,
                              height: 80,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.espresso,
                            ),
                          ),
                          Text(
                            AppFormatters.price(p.effectivePrice),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            height: 32,
                            child: OutlinedButton(
                              onPressed: () => cart.addItem(p),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text('+ Add', style: TextStyle(fontSize: 12.5)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

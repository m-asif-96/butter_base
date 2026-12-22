import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/common/widgets/product_grid.dart';
import '../../../core/common/widgets/store_page_shell.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/product_model.dart';
import '../../../core/routes/app_pages.dart';

class OccasionController extends StoreShellController {
  final slug = ''.obs;
  final products = <ProductModel>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    load(Get.parameters['slug'] ?? '');
  }

  Future<void> load(String s) async {
    slug.value = s;
    isLoading.value = true;
    try {
      products.assignAll(await api.getProductsByOccasion(s));
    } catch (_) {
      products.clear();
    } finally {
      isLoading.value = false;
    }
  }
}

/// `/occasions/:slug` — products tagged for an occasion.
class OccasionView extends GetView<OccasionController> {
  const OccasionView({super.key});

  @override
  Widget build(BuildContext context) {
    return StorePageShell(
      controller: controller,
      child: Obx(() {
        final slug = controller.slug.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in AppConstants.occasions)
                  ChoiceChip(
                    label: Text('${o.emoji}  ${o.label}'),
                    selected: o.slug == slug,
                    selectedColor: AppColors.butterTint,
                    onSelected: (_) => controller.load(o.slug),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              '${AppConstants.occasionLabel(slug)} Treats',
              style: GoogleFonts.playfairDisplay(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 20),
            if (slug == 'corporate') ...[
              _CorporateBanner(),
              const SizedBox(height: 24),
            ],
            if (controller.isLoading.value)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.butterGold),
                ),
              )
            else if (controller.products.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Column(
                    children: [
                      const Text(
                        'We are adding treats for this occasion soon.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: controller.goToCustomCake,
                        child: const Text('Design a custom cake instead'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ProductGrid(products: controller.products.toList()),
          ],
        );
      }),
    );
  }
}

class _CorporateBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.butterTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.butterYellow),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          const Text(
            'Ordering for an office, event or 25+ guests? Get a bulk quote.',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.espresso,
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.toNamed(AppRoutes.corporate),
            child: const Text('Request a Corporate Quote'),
          ),
        ],
      ),
    );
  }
}

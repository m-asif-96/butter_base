import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/announcement_bar_widget.dart';
import '../../../../core/common/widgets/bakery_image.dart';
import '../../../../core/common/widgets/product_card_widget.dart';
import '../../../../core/common/widgets/store_footer_widget.dart';
import '../../../../core/common/widgets/store_header_widget.dart';
import '../../../../core/common/widgets/whatsapp_fab_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../home_module/widgets/mobile_nav_drawer.dart';
import '../controller/category_controller.dart';

/// Butter Base Category Page — matches shopify-custom category-page.blade.php.
class CategoryView extends GetView<CategoryController> {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = ResponsiveLayout.horizontalPadding(width);

    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Obx(
        () => MobileNavDrawer(
          categories: controller.categories.toList(),
          onCategoryTap: controller.selectCategory,
          onCustomCakeTap: controller.goToCustomCake,
          onCartTap: controller.goToCart,
        ),
      ),
      body: Obx(() {
        final announcement = controller.announcement.value;
        final category = controller.currentCategory.value;
        final items = controller.visibleProducts;

        return Stack(
          children: [
            Column(
              children: [
                if (announcement != null)
                  AnnouncementBarWidget(announcement: announcement),
                StoreHeaderWidget(
                  categories: controller.categories.toList(),
                  onHomeTap: controller.goToHome,
                  onCategoryTap: controller.selectCategory,
                  onCustomCakeTap: controller.goToCustomCake,
                  onCartTap: controller.goToCart,
                  onMenuTap: controller.openMenu,
                ),
                Expanded(
                  child: controller.isLoading.value
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.butterGold,
                          ),
                        )
                      : SingleChildScrollView(
                          controller: controller.scrollController,
                          child: Column(
                            children: [
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: AppConstants.maxContentWidth,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: padding,
                                      vertical: width >= 768 ? 36 : 24,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildBreadcrumb(category),
                                        const SizedBox(height: 18),
                                        if (category != null)
                                          _buildCategoryHeader(
                                            category,
                                            items.length,
                                            width,
                                          ),
                                        const SizedBox(height: 20),
                                        _buildCategoryChips(),
                                        const SizedBox(height: 22),
                                        _buildToolbar(width),
                                        if (controller.activeSlug.value ==
                                            'custom-cakes') ...[
                                          const SizedBox(height: 22),
                                          _buildCustomCakeStrip(),
                                        ],
                                        const SizedBox(height: 28),
                                        if (items.isEmpty)
                                          _buildEmptyState()
                                        else
                                          _buildGrid(items, width),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
                              StoreFooterWidget(
                                categories: controller.categories.toList(),
                                onCategoryTap: controller.selectCategory,
                                onCustomCakeTap: controller.goToCustomCake,
                                onCartTap: controller.goToCart,
                                onBackToTop: controller.scrollToTop,
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
            const Positioned(
              right: 18,
              bottom: 18,
              child: WhatsAppFabWidget(),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildBreadcrumb(CategoryModel? category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          InkWell(
            onTap: controller.goToHome,
            child: const Text(
              'Home',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text('/', style: TextStyle(color: AppColors.textMuted)),
          Text(
            category?.name ?? controller.activeSlug.value,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.espresso,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(
    CategoryModel category,
    int itemCount,
    double width,
  ) {
    final isWide = width >= 640;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 24 : 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.butterTint, AppColors.surfaceWarm],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.butterYellow.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BakeryImage(
              source: category.imageUrl,
              width: isWide ? 96 : 72,
              height: isWide ? 96 : 72,
            ),
          ),
          SizedBox(width: isWide ? 20 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: isWide ? 34 : 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                if (category.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    category.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '$itemCount ${itemCount == 1 ? 'treat' : 'treats'} available',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cocoa,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: controller.categories.map((cat) {
        final selected = cat.slug == controller.activeSlug.value;
        return ChoiceChip(
          selected: selected,
          label: Text(cat.name),
          selectedColor: AppColors.butterYellow,
          backgroundColor: AppColors.surface,
          side: BorderSide(
            color: selected ? AppColors.butterGold : AppColors.border,
          ),
          labelStyle: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: AppColors.espresso,
          ),
          showCheckmark: false,
          onSelected: (_) => controller.selectCategory(cat),
        );
      }).toList(),
    );
  }

  Widget _buildToolbar(double width) {
    final isWide = width >= 640;
    final searchField = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search treats...',
          isDense: true,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: controller.clearSearch,
                )
              : null,
        ),
      ),
    );

    final sortDropdown = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.sortBy.value,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.espresso,
          ),
          items: const [
            DropdownMenuItem(value: 'newest', child: Text('Sort: Newest')),
            DropdownMenuItem(
              value: 'price_asc',
              child: Text('Price: Low to High'),
            ),
            DropdownMenuItem(
              value: 'price_desc',
              child: Text('Price: High to Low'),
            ),
          ],
          onChanged: controller.changeSort,
        ),
      ),
    );

    if (isWide) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [searchField, sortDropdown],
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [searchField, sortDropdown],
    );
  }

  Widget _buildCustomCakeStrip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.espresso,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, color: AppColors.butterYellow),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Want a completely custom design, flavor & cake message?',
                  style: TextStyle(
                    color: AppColors.textOnDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: controller.goToCustomCake,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.butterYellow,
              foregroundColor: AppColors.espresso,
            ),
            icon: const Icon(Icons.cake_outlined, size: 17),
            label: const Text('Open Cake Builder'),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<dynamic> items, double width) {
    final cols = ResponsiveLayout.productGridColumns(width);
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = width >= 768 ? 20.0 : 12.0;
        final itemW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing + 4,
          children: items
              .map(
                (p) => SizedBox(
                  width: itemW,
                  child: ProductCardWidget(
                    product: p,
                    onTap: () => controller.goToProduct(p),
                    onAddToCart: () => controller.addToCart(p),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cake_outlined,
            size: 44,
            color: AppColors.crustBrown,
          ),
          const SizedBox(height: 12),
          Text(
            controller.searchQuery.value.isNotEmpty
                ? 'No treats matched your search'
                : 'Fresh batches coming soon!',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try another category or message us on WhatsApp for a custom bake.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              if (controller.searchQuery.value.isNotEmpty)
                OutlinedButton(
                  onPressed: controller.clearSearch,
                  child: const Text('Clear Search'),
                ),
              ElevatedButton(
                onPressed: controller.goToHome,
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

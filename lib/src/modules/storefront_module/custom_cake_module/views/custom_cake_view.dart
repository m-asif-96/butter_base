import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/announcement_bar_widget.dart';
import '../../../../core/common/widgets/store_footer_widget.dart';
import '../../../../core/common/widgets/store_header_widget.dart';
import '../../../../core/common/widgets/whatsapp_fab_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../home_module/widgets/mobile_nav_drawer.dart';
import '../controller/custom_cake_controller.dart';
import '../models/custom_cake_models.dart';
import '../widgets/builder_step_card.dart';
import '../widgets/cake_summary_panel.dart';

/// Butter Base Customize Cake Builder Page (`/custom-cake`).
class CustomCakeView extends GetView<CustomCakeController> {
  const CustomCakeView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = ResponsiveLayout.horizontalPadding(width);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Obx(
        () => MobileNavDrawer(
          categories: controller.categories.toList(),
          onCategoryTap: controller.goToCategory,
          onCustomCakeTap: () {},
          onCartTap: controller.goToCart,
        ),
      ),
      body: Obx(() {
        final announcement = controller.announcement.value;
        return Stack(
          children: [
            Column(
              children: [
                if (announcement != null)
                  AnnouncementBarWidget(announcement: announcement),
                StoreHeaderWidget(
                  categories: controller.categories.toList(),
                  onHomeTap: controller.goToHome,
                  onCategoryTap: controller.goToCategory,
                  onCustomCakeTap: controller.scrollToTop,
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
                              _buildHeroHeader(width, padding),
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: AppConstants.maxContentWidth,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: padding,
                                      vertical: isDesktop ? 36 : 24,
                                    ),
                                    child: isDesktop
                                        ? Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                flex: 7,
                                                child: _buildFormSteps(context),
                                              ),
                                              const SizedBox(width: 28),
                                              Expanded(
                                                flex: 4,
                                                child: CakeSummaryPanel(
                                                  controller: controller,
                                                ),
                                              ),
                                            ],
                                          )
                                        : Column(
                                            children: [
                                              _buildFormSteps(context),
                                              const SizedBox(height: 24),
                                              CakeSummaryPanel(
                                                controller: controller,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
                              StoreFooterWidget(
                                categories: controller.categories.toList(),
                                onCategoryTap: controller.goToCategory,
                                onCustomCakeTap: controller.scrollToTop,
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

  Widget _buildHeroHeader(double width, double padding) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.butterTint, AppColors.surfaceWarm],
        ),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: padding,
              vertical: width >= 768 ? 38 : 26,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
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
                        ),
                      ),
                    ),
                    const Text('/', style: TextStyle(color: AppColors.textMuted)),
                    const Text(
                      'Customize a Cake',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.espresso,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Design Your Dream Cake',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: width >= 768 ? 40 : 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pick your size, flavors, buttercream style & inspiration photo — baked fresh to order with 48 hours advance notice.',
                  style: TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormSteps(BuildContext context) {
    return Column(
      children: [
        // Step 1: Weight & Tiers
        BuilderStepCard(
          stepNumber: 1,
          title: 'Choose Size & Tiers',
          subtitle: 'Select the weight based on your guest count.',
          child: Obx(
            () => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(CakeCatalog.weights.length, (index) {
                final w = CakeCatalog.weights[index];
                final selected = controller.selectedWeightIndex.value == index;
                return InkWell(
                  onTap: () => controller.selectWeight(index),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 158,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.butterTint : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? AppColors.butterGold
                            : AppColors.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w.label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.espresso,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          w.servings,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppFormatters.price(w.basePrice),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cocoa,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Step 2: Shape
        BuilderStepCard(
          stepNumber: 2,
          title: 'Cake Shape',
          child: Obx(
            () => _chipSelector(
              options: CakeCatalog.shapes,
              selected: controller.selectedShape.value,
              onSelect: controller.selectShape,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Step 3: Sponge & Filling
        BuilderStepCard(
          stepNumber: 3,
          title: 'Sponge Flavor & Filling',
          subtitle: 'Mix and match your favourite Butter Base flavors.',
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sponge',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 8),
                _chipSelector(
                  options: CakeCatalog.sponges,
                  selected: controller.selectedSponge.value,
                  onSelect: controller.selectSponge,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Filling / Core',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 8),
                _chipSelector(
                  options: CakeCatalog.fillings,
                  selected: controller.selectedFilling.value,
                  onSelect: controller.selectFilling,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Step 4: Frosting & Theme Color
        BuilderStepCard(
          stepNumber: 4,
          title: 'Frosting Finish & Color Theme',
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _chipSelector(
                  options: CakeCatalog.frostings,
                  selected: controller.selectedFrosting.value,
                  onSelect: controller.selectFrosting,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Color Palette',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: CakeCatalog.colors.map((c) {
                    final selected =
                        controller.selectedColor.value.label == c.label;
                    return InkWell(
                      onTap: () => controller.selectColor(c),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.butterTint
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: selected
                                ? AppColors.butterGold
                                : AppColors.border,
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: c.color,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.borderStrong),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              c.label,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: AppColors.espresso,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Step 5: Message & Add-ons
        BuilderStepCard(
          stepNumber: 5,
          title: 'Cake Message & Add-ons',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller.messageController,
                maxLength: 40,
                decoration: const InputDecoration(
                  labelText: 'Message written on cake',
                  hintText: 'e.g. Happy Birthday Sara!',
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Optional Extras',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CakeCatalog.addOns.map((a) {
                    final selected = controller.selectedAddOnIds.contains(a.id);
                    return FilterChip(
                      selected: selected,
                      selectedColor: AppColors.strawberrySoft,
                      checkmarkColor: AppColors.cherryRed,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: selected
                            ? AppColors.strawberry
                            : AppColors.border,
                      ),
                      label: Text(
                        '${a.label} (+${AppFormatters.price(a.price)})',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: AppColors.espresso,
                        ),
                      ),
                      onSelected: (_) => controller.toggleAddOn(a.id),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Step 6: Reference Photo & Extra Notes
        BuilderStepCard(
          stepNumber: 6,
          title: 'Inspiration / Reference Photo',
          subtitle:
              'Upload a design photo (will sync straight to Firebase Storage once connected).',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final bytes = controller.referenceImageBytes.value;
                if (bytes != null) {
                  return Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.memory(
                          bytes,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.referenceImageName.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.espresso,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: controller.pickReferencePhoto,
                                  child: const Text('Change'),
                                ),
                                TextButton(
                                  onPressed: controller.removeReferencePhoto,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                  ),
                                  child: const Text('Remove'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                return InkWell(
                  onTap: controller.pickReferencePhoto,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 32,
                          color: AppColors.cocoa,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Click to upload inspiration photo',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.espresso,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'JPG or PNG — optional',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              TextField(
                controller: controller.notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Extra design notes / allergies',
                  hintText:
                      'Share ribbons, pearls, nut allergies, or exact shades you want...',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Step 7: Delivery / Pickup Date & Time Slot
        BuilderStepCard(
          stepNumber: 7,
          title: 'Delivery / Pickup Schedule',
          subtitle: 'Minimum 48 hours advance notice required.',
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      selected: controller.isDelivery.value,
                      selectedColor: AppColors.butterYellow,
                      showCheckmark: false,
                      label: const Text('Home Delivery'),
                      onSelected: (_) => controller.setFulfillment(true),
                    ),
                    ChoiceChip(
                      selected: !controller.isDelivery.value,
                      selectedColor: AppColors.butterYellow,
                      showCheckmark: false,
                      label: const Text('Self Pickup'),
                      onSelected: (_) => controller.setFulfillment(false),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => controller.pickDate(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppColors.cocoa,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppFormatters.shortDate(
                            controller.deliveryDate.value,
                          ),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.espresso,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Change Date',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.strawberry,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Preferred Time Slot',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 8),
                _chipSelector(
                  options: CakeCatalog.timeSlots,
                  selected: controller.selectedTimeSlot.value,
                  onSelect: controller.selectTimeSlot,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chipSelector({
    required List<String> options,
    required String selected,
    required ValueChanged<String> onSelect,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final isActive = opt == selected;
        return ChoiceChip(
          selected: isActive,
          selectedColor: AppColors.butterYellow,
          backgroundColor: AppColors.surface,
          showCheckmark: false,
          side: BorderSide(
            color: isActive ? AppColors.butterGold : AppColors.border,
          ),
          label: Text(
            opt,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: AppColors.espresso,
            ),
          ),
          onSelected: (_) => onSelect(opt),
        );
      }).toList(),
    );
  }
}

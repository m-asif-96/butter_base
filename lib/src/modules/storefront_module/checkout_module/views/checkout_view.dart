import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/announcement_bar_widget.dart';
import '../../../../core/common/widgets/bakery_image.dart';
import '../../../../core/common/widgets/store_footer_widget.dart';
import '../../../../core/common/widgets/store_header_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/delivery_zones.dart';
import '../../../../core/common/widgets/add_ons_strip.dart';
import '../../../../core/utils/delivery_schedule.dart';
import '../../../../core/utils/formatters.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../home_module/widgets/mobile_nav_drawer.dart';
import '../controller/checkout_controller.dart';

/// Butter Base Checkout Page (`/checkout`) matching shopify-custom checkout.blade.php.
class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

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
          onCustomCakeTap: controller.goToCustomCake,
          onCartTap: controller.goToCart,
        ),
      ),
      body: Obx(() {
        final announcement = controller.announcement.value;
        return Column(
          children: [
            if (announcement != null)
              AnnouncementBarWidget(announcement: announcement),
            StoreHeaderWidget(
              categories: controller.categories.toList(),
              onHomeTap: controller.goToHome,
              onCategoryTap: controller.goToCategory,
              onCustomCakeTap: controller.goToCustomCake,
              onCartTap: controller.goToCart,
              onMenuTap: controller.openMenu,
            ),
            Expanded(
              child: SingleChildScrollView(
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
                            vertical: isDesktop ? 40 : 24,
                          ),
                          child: Form(
                            key: controller.formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Checkout',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: isDesktop ? 38 : 28,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.espresso,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Guest checkout — no account required!',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                _buildConsentBanner(),
                                const SizedBox(height: 24),
                                if (isDesktop)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 7,
                                        child: _buildForms(),
                                      ),
                                      const SizedBox(width: 28),
                                      Expanded(
                                        flex: 4,
                                        child: _buildSummary(),
                                      ),
                                    ],
                                  )
                                else
                                  Column(
                                    children: [
                                      _buildForms(),
                                      const SizedBox(height: 24),
                                      _buildSummary(),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    StoreFooterWidget(
                      categories: controller.categories.toList(),
                      onCategoryTap: controller.goToCategory,
                      onCustomCakeTap: controller.goToCustomCake,
                      onCartTap: controller.goToCart,
                      onBackToTop: controller.scrollToTop,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildConsentBanner() {
    return Obx(
      () => Material(
        color: AppColors.butterTint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: AppColors.butterYellow.withValues(alpha: 0.65),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: CheckboxListTile(
            value: controller.purchasePopupConsent.value,
            onChanged: controller.togglePopupConsent,
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.cocoa,
            title: const Text(
              'Optional: show my first name, city, and purchased treat in the recent-order popup. My phone number and address always stay private.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForms() {
    return Column(
      children: [
        // Contact & Delivery Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contact & Delivery Details',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: controller.nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  hintText: 'e.g. Ayesha Khan',
                ),
                validator: (v) => controller.validateRequired(v, 'Full Name'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone / WhatsApp *',
                        hintText: '03XX-XXXXXXX',
                      ),
                      validator: controller.validatePhone,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email (optional)',
                        hintText: 'you@email.com',
                      ),
                      validator: controller.validateOptionalEmail,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller.addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Delivery Address *',
                  hintText: 'House / Street / Sector / Landmark',
                ),
                validator: (v) =>
                    controller.validateRequired(v, 'Delivery Address'),
              ),
              const SizedBox(height: 14),
              Obx(
                () => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: controller.selectedCity.value,
                        decoration: const InputDecoration(labelText: 'City *'),
                        items: [
                          for (final c in DeliveryZones.cities)
                            DropdownMenuItem(value: c, child: Text(c)),
                        ],
                        onChanged: controller.selectCity,
                        validator: (v) => v == null ? 'Choose your city' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        // Rebuild when the city changes so the old area resets.
                        key: ValueKey(controller.selectedCity.value),
                        initialValue: controller.selectedArea.value,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Area *'),
                        items: [
                          for (final a in controller.areas)
                            DropdownMenuItem(value: a, child: Text(a)),
                        ],
                        onChanged: controller.selectArea,
                        validator: (v) => v == null ? 'Choose your area' : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'We currently deliver in Rawalpindi & Islamabad only. Area not listed? Message us on WhatsApp.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller.deliveryNoteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Delivery Instructions (optional)',
                  hintText: 'e.g. Deliver after 5 PM, call upon arrival',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildScheduleCard(),
        const AddOnsStrip(),
        const SizedBox(height: 20),

        // Payment Method Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Method',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 14),
                _paymentTile(
                  value: 'cod',
                  title: 'Cash on Delivery (COD)',
                  subtitle: 'Pay cash when your fresh order arrives.',
                  icon: Icons.payments_outlined,
                ),
                const SizedBox(height: 10),
                _paymentTile(
                  value: 'bank',
                  title: 'JazzCash Transfer',
                  subtitle:
                      'Send the total to JazzCash ${AppConstants.jazzcashNumber}'
                      '${AppConstants.jazzcashAccountTitle.isEmpty ? '' : ' (${AppConstants.jazzcashAccountTitle})'}'
                      ' from JazzCash, Easypaisa or any bank app, then WhatsApp us the receipt. '
                      'Payment steps are shown after you place the order.',
                  icon: Icons.phone_android_rounded,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Obx(() {
        final dates = controller.availableDates;
        final selDate = controller.selectedDate.value;
        final slots = controller.availableSlots;
        final selSlot = controller.selectedSlot.value;
        final custom = controller.cart.hasCustomCake;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery Date & Time',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              custom
                  ? 'Your bag has a custom cake — earliest delivery is ${DeliverySchedule.customCakeLeadHours} hours from now.'
                  : 'Same-day delivery available when ordered at least ${DeliverySchedule.regularLeadHours} hours before the slot.',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 74,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: dates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final d = dates[i];
                  final sel = selDate != null &&
                      DeliverySchedule.isoDate(d) == DeliverySchedule.isoDate(selDate);
                  final now = DateTime.now();
                  final isToday = DeliverySchedule.isoDate(d) == DeliverySchedule.isoDate(now);
                  final isTomorrow = DeliverySchedule.isoDate(d) ==
                      DeliverySchedule.isoDate(now.add(const Duration(days: 1)));
                  return _choiceBox(
                    selected: sel,
                    onTap: () => controller.selectDate(d),
                    width: 72,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isToday ? 'Today' : isTomorrow ? 'Tmrw' : DateFormat('EEE').format(d),
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        Text(
                          DateFormat('d').format(d),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.espresso,
                          ),
                        ),
                        Text(
                          DateFormat('MMM').format(d),
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in slots)
                  _choiceBox(
                    selected: s.label == selSlot,
                    onTap: () => controller.selectSlot(s.label),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Text(
                        s.label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.espresso,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (controller.scheduleError.value.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                controller.scheduleError.value,
                style: const TextStyle(color: AppColors.strawberry, fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.giftNoteController,
              maxLines: 2,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Gift note / card message (optional)',
                hintText: 'e.g. Happy Birthday Ammi! Love, Sara',
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _choiceBox({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
    double? width,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: selected ? AppColors.butterTint : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.butterGold : AppColors.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _paymentTile({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = controller.paymentMethod.value == value;
    return InkWell(
      onTap: () => controller.setPaymentMethod(value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.butterTint : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.butterGold : AppColors.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.cocoa : AppColors.textMuted,
              size: 20,
            ),
            const SizedBox(width: 12),
            Icon(icon, color: AppColors.cocoa, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.espresso,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.butterYellow.withValues(alpha: 0.7),
            width: 1.3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 14),
            ...controller.cart.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: BakeryImage(
                        source: item.product.imageUrl,
                        width: 48,
                        height: 48,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.espresso,
                            ),
                          ),
                          Text(
                            'Qty ${item.quantity}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppFormatters.price(item.subtotal),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.espresso,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 22),
            _totalRow('Subtotal', AppFormatters.price(controller.subtotal)),
            const SizedBox(height: 8),
            _totalRow(
              'Delivery Estimate',
              !controller.hasArea
                  ? 'Select area'
                  : controller.deliveryFee == 0
                  ? 'Free'
                  : AppFormatters.price(controller.deliveryFee),
            ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                Text(
                  AppFormatters.price(controller.total),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.espresso,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.placeOrder,
                icon: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline_rounded, size: 19),
                label: Text(
                  controller.isSubmitting.value
                      ? 'Placing Order...'
                      : 'Place Order',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.espresso,
          ),
        ),
      ],
    );
  }
}

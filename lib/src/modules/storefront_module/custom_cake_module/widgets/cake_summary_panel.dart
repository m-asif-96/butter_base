import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../controller/custom_cake_controller.dart';

/// Live estimate summary panel with mini color/message plaque preview and dual CTAs.
class CakeSummaryPanel extends StatelessWidget {
  const CakeSummaryPanel({super.key, required this.controller});

  final CustomCakeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final weight = controller.currentWeight;
      final color = controller.selectedColor.value;
      final message = controller.cakeMessagePreview.value;
      final addOns = controller.selectedAddOnLabels;

      return Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.butterYellow.withValues(alpha: 0.75),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.espresso.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Live cake-top color & message preview plaque
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: color.color.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.color, width: 2),
              ),
              child: Column(
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: color.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.espresso.withValues(alpha: 0.14),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      message.isEmpty ? 'Your Cake' : message,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: message.isEmpty ? 12 : 10,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: color.color.computeLuminance() > 0.55
                            ? AppColors.espresso
                            : Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${weight.label}  •  ${controller.selectedShape.value}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.espresso,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Your Custom Summary',
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 12),
            _summaryRow('Size', '${weight.label} (${weight.servings})'),
            _summaryRow('Shape', controller.selectedShape.value),
            _summaryRow('Sponge', controller.selectedSponge.value),
            _summaryRow('Filling', controller.selectedFilling.value),
            _summaryRow('Finish', controller.selectedFrosting.value),
            _summaryRow('Theme Color', color.label),
            if (message.isNotEmpty) _summaryRow('Message', '"$message"'),
            if (addOns.isNotEmpty) _summaryRow('Add-ons', addOns.join(', ')),
            _summaryRow(
              controller.isDelivery.value ? 'Delivery' : 'Pickup',
              '${AppFormatters.shortDate(controller.deliveryDate.value)}\n${controller.selectedTimeSlot.value}',
            ),
            if (controller.referenceImageName.value.isNotEmpty)
              _summaryRow('Ref Photo', controller.referenceImageName.value),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Estimated Total',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      AppFormatters.price(controller.estimatedTotal),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.espresso,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Final quote confirmed on WhatsApp for intricate designs or delivery distance.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: controller.addCustomCakeToCart,
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: const Text('Add Custom Cake to Bag'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: controller.sendQuoteOnWhatsApp,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.success,
                  side: const BorderSide(color: AppColors.success),
                ),
                icon: const Icon(Icons.chat_rounded, size: 18),
                label: const Text('Send Quote on WhatsApp'),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.espresso,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/common/widgets/store_footer_widget.dart';
import '../../../../core/common/widgets/store_header_widget.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/order_model.dart';
import '../../../../core/utils/formatters.dart';
import '../controller/order_confirmation_controller.dart';

/// Butter Base Order Confirmation Page (`/orders/:orderNumber`)
/// matching shopify-custom order-confirmation.blade.php.
class OrderConfirmationView extends GetView<OrderConfirmationController> {
  const OrderConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        final order = controller.order.value;
        return Column(
          children: [
            StoreHeaderWidget(
              categories: controller.categories.toList(),
              onHomeTap: controller.goToHome,
              onCategoryTap: controller.goToCategory,
              onCustomCakeTap: controller.goToCustomCake,
              onCartTap: controller.goToCart,
              onMenuTap: controller.goToHome,
            ),
            Expanded(
              child: controller.isLoading.value
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.butterGold,
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 740),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 48,
                                ),
                                child: order == null
                                    ? _buildNotFound()
                                    : _buildReceipt(order),
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                          StoreFooterWidget(
                            categories: controller.categories.toList(),
                            onCategoryTap: controller.goToCategory,
                            onCustomCakeTap: controller.goToCustomCake,
                            onCartTap: controller.goToCart,
                            onBackToTop: () {},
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

  Widget _buildReceipt(OrderModel order) {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: AppColors.successSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            size: 38,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Thank you, ${order.customerName}!',
          textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.espresso,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your Butter Base order has been placed. Tap below to send a quick confirmation on WhatsApp for fastest baking slot lock-in.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.5,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ORDER NUMBER',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        order.orderNumber,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.espresso,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      _badge(
                        order.status.toUpperCase(),
                        AppColors.butterTint,
                        AppColors.espresso,
                      ),
                      _badge(
                        order.paymentStatus.toUpperCase(),
                        AppColors.strawberrySoft,
                        AppColors.cherryRed,
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 28),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nameSnapshot,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.espresso,
                              ),
                            ),
                            Text(
                              'Qty ${item.quantity} × ${AppFormatters.price(item.priceSnapshot)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (item.optionsLabel.isNotEmpty)
                              Text(
                                item.optionsLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.strawberry,
                                ),
                              ),
                            if ((item.cakeMessage ?? '').isNotEmpty)
                              Text(
                                'On cake: "${item.cakeMessage}"',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.espresso,
                                ),
                              ),
                            if (item.customNote != null &&
                                item.customNote!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  item.customNote!,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppFormatters.price(item.subtotal),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.espresso,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    AppFormatters.price(order.total),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.espresso,
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Wrap(
                spacing: 32,
                runSpacing: 14,
                children: [
                  SizedBox(
                    width: 260,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DELIVERY ADDRESS',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.fullAddress,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.espresso,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PAYMENT METHOD',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.paymentMethodLabel,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.espresso,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (order.deliveryDate.isNotEmpty)
                    SizedBox(
                      width: 240,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DELIVERY',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${order.deliveryDate}\n${order.deliverySlot}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.espresso,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (controller.awaitingTransfer) ...[
          const SizedBox(height: 22),
          _buildJazzcashCard(order),
        ],
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: controller.confirmOnWhatsApp,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.whatsapp,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.chat_rounded, size: 18),
              label: const Text('Confirm Order on WhatsApp'),
            ),
            OutlinedButton(
              onPressed: controller.goToHome,
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildJazzcashCard(OrderModel order) {
    Widget step(String n, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: AppColors.cocoa,
                child: Text(n,
                    style: const TextStyle(fontSize: 11, color: Colors.white)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
            ],
          ),
        );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.butterTint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.butterGold, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Complete your payment',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'JazzCash: ${AppConstants.jazzcashNumber}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.espresso,
                ),
              ),
              OutlinedButton.icon(
                onPressed: controller.copyJazzcashNumber,
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy'),
              ),
            ],
          ),
          if (AppConstants.jazzcashAccountTitle.isNotEmpty)
            Text('Account title: ${AppConstants.jazzcashAccountTitle}'),
          Text(
            'Amount: ${AppFormatters.price(order.total)}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          step('1', 'Open JazzCash, Easypaisa or your bank app and send ${AppFormatters.price(order.total)} to ${AppConstants.jazzcashNumber} (JazzCash).'),
          step('2', 'Take a screenshot of the payment receipt.'),
          step('3', 'Tap the button below and attach the screenshot in WhatsApp. We will confirm your order once payment is verified.'),
          const SizedBox(height: 6),
          ElevatedButton.icon(
            onPressed: controller.sendReceiptOnWhatsApp,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.whatsapp,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.receipt_long_rounded, size: 18),
            label: const Text('Send Payment Receipt on WhatsApp'),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildNotFound() {
    return Column(
      children: [
        const Icon(Icons.receipt_long_outlined,
            size: 48, color: AppColors.crustBrown),
        const SizedBox(height: 12),
        Text(
          'Order not found',
          style: GoogleFonts.playfairDisplay(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.espresso,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: controller.goToHome,
          child: const Text('Back to Home'),
        ),
      ],
    );
  }
}

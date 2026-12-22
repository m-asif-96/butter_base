import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/order_model.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';
import '../../../../core/utils/formatters.dart';

/// Loads order receipt & prepares WhatsApp confirmation message.
class OrderConfirmationController extends GetxController {
  final IApiRepository _api = Get.find<IApiRepository>();

  final isLoading = true.obs;
  final categories = <CategoryModel>[].obs;
  final order = Rxn<OrderModel>();

  @override
  void onInit() {
    super.onInit();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    isLoading.value = true;
    try {
      categories.assignAll(await _api.getCategories());
      final arg = Get.arguments;
      if (arg is OrderModel) {
        order.value = arg;
      } else {
        final number = Get.parameters['orderNumber'] ?? '';
        order.value = await _api.getOrderByNumber(number);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmOnWhatsApp() async {
    final o = order.value;
    if (o == null) return;
    final msg = StringBuffer()
      ..writeln('Assalam-o-Alaikum Butter Base! I just placed an order:')
      ..writeln('• Order #: ${o.orderNumber}')
      ..writeln('• Name: ${o.customerName}')
      ..writeln('• Phone: ${o.phone}')
      ..writeln('• Address: ${o.fullAddress}')
      ..writeln('• Delivery: ${o.deliveryDate} (${o.deliverySlot})')
      ..writeln('• Payment: ${o.paymentMethodLabel}')
      ..writeln('• Items:');
    for (final item in o.items) {
      msg.writeln(
        '  - ${item.nameSnapshot} x${item.quantity} (${AppFormatters.price(item.subtotal)})',
      );
      if (item.optionsLabel.isNotEmpty) msg.writeln('    ${item.optionsLabel}');
      if ((item.cakeMessage ?? '').isNotEmpty) {
        msg.writeln('    On cake: "${item.cakeMessage}"');
      }
      if (item.customNote != null && item.customNote!.trim().isNotEmpty) {
        msg.writeln('    Note: ${item.customNote}');
      }
    }
    if (o.giftNote.isNotEmpty) msg.writeln('• Gift note: ${o.giftNote}');
    msg.writeln('• Total: ${AppFormatters.price(o.total)}');

    final uri = Uri.parse(AppConstants.whatsappUrl(msg.toString()));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  bool get awaitingTransfer {
    final o = order.value;
    return o != null && o.paymentMethod == 'bank' && o.paymentStatus != 'paid';
  }

  void copyJazzcashNumber() {
    Clipboard.setData(
      ClipboardData(text: AppConstants.jazzcashNumber.replaceAll('-', '')),
    );
    Get.snackbar(
      'Copied',
      'JazzCash number copied',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      maxWidth: 360,
    );
  }

  /// Opens WhatsApp with the order details; customer attaches the screenshot.
  Future<void> sendReceiptOnWhatsApp() async {
    final o = order.value;
    if (o == null) return;
    final msg = 'Assalam-o-Alaikum Butter Base! I have sent ${AppFormatters.price(o.total)} '
        'by JazzCash for order ${o.orderNumber} (${o.customerName}). '
        'Payment receipt screenshot attached.';
    final uri = Uri.parse(AppConstants.whatsappUrl(msg));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void goToHome() => Get.offAllNamed(AppRoutes.home);
  void goToCategory(CategoryModel cat) =>
      Get.toNamed('${AppRoutes.category}/${cat.slug}', arguments: cat);
  void goToCustomCake() => Get.toNamed(AppRoutes.customCake);
  void goToCart() => Get.toNamed(AppRoutes.cart);
}

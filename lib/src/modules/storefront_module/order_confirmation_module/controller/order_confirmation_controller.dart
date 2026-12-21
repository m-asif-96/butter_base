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
      ..writeln('• Address: ${o.address}, ${o.city}')
      ..writeln('• Payment: ${o.paymentMethodLabel}')
      ..writeln('• Items:');
    for (final item in o.items) {
      msg.writeln(
        '  - ${item.nameSnapshot} x${item.quantity} (${AppFormatters.price(item.subtotal)})',
      );
      if (item.customNote != null && item.customNote!.trim().isNotEmpty) {
        msg.writeln('    Note: ${item.customNote}');
      }
    }
    msg.writeln('• Total: ${AppFormatters.price(o.total)}');

    final uri = Uri.parse(AppConstants.whatsappUrl(msg.toString()));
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

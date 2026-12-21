import 'package:get/get.dart';

import '../controller/order_confirmation_controller.dart';

/// GetX binding for the Order Confirmation route (`/orders/:orderNumber`).
class OrderConfirmationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderConfirmationController>(
      () => OrderConfirmationController(),
    );
  }
}

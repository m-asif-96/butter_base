import 'package:get/get.dart';

import '../controller/checkout_controller.dart';

/// GetX binding for the Checkout route (`/checkout`).
class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CheckoutController>(() => CheckoutController());
  }
}

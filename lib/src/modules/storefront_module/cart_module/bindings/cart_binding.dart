import 'package:get/get.dart';

import '../controller/cart_page_controller.dart';

/// GetX binding for the Cart page (`/cart`).
class CartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CartPageController>(() => CartPageController());
  }
}

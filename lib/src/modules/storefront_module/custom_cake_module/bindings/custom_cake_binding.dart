import 'package:get/get.dart';

import '../controller/custom_cake_controller.dart';

/// GetX binding for the Customize Cake builder route (`/custom-cake`).
class CustomCakeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomCakeController>(() => CustomCakeController());
  }
}

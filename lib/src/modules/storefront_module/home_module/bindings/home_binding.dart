import 'package:get/get.dart';

import '../controller/home_controller.dart';

/// GetX binding for the Storefront Home route.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}

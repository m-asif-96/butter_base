import 'package:get/get.dart';

import '../controller/category_controller.dart';

/// GetX binding for the Category / Collection route (`/category/:slug`).
class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryController>(() => CategoryController());
  }
}

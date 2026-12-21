import 'package:get/get.dart';

import '../controller/product_detail_controller.dart';

/// GetX binding for the Product Detail route (`/products/:slug`).
class ProductDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductDetailController>(() => ProductDetailController());
  }
}

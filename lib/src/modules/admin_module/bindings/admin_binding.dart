import 'package:get/get.dart';

import '../controller/admin_controller.dart';

/// GetX binding for the Butter Base Admin Panel (`/admin`).
class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminController>(() => AdminController());
  }
}

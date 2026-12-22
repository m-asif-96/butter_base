import 'package:get/get.dart';

import '../../../core/services/firebase/admin_auth_service.dart';
import '../controller/admin_controller.dart';

/// GetX binding for the Butter Base Admin Panel (`/admin`).
class AdminBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AdminAuthService>()) {
      Get.put(AdminAuthService(), permanent: true);
    }
    Get.lazyPut<AdminController>(() => AdminController());
  }
}

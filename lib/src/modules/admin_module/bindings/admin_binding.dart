import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';

import '../../../core/services/firebase/admin_auth_service.dart';
import '../controller/admin_controller.dart';

/// GetX binding for the Butter Base Admin Panel (`/admin`).
class AdminBinding extends Bindings {
  @override
  void dependencies() {
    if (Firebase.apps.isNotEmpty && !Get.isRegistered<AdminAuthService>()) {
      Get.put(AdminAuthService(), permanent: true);
    }
    Get.lazyPut<AdminController>(() => AdminController());
  }
}

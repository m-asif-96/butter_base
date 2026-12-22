import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';

import '../common/main_app_controller/cart_controller.dart';
import '../common/main_app_controller/wishlist_controller.dart';
import '../constants/app_constants.dart';
import '../services/api_client/repository/i_api_repository.dart';
import '../services/api_client/repository/mock_bakery_repository.dart';
import '../services/firebase/firebase_bakery_repository.dart';

/// App-wide GetX dependency injection (rules/ARCHITECTURE.md).
/// Uses real Cloud Firestore when Firebase is initialized, and gracefully falls
/// back to [MockBakeryRepository] in widget tests where Firebase isn't booted.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IApiRepository>(
      () => (AppConstants.useFirebase && Firebase.apps.isNotEmpty)
          ? FirebaseBakeryRepository()
          : MockBakeryRepository(),
      fenix: true,
    );
    Get.put<CartController>(CartController(), permanent: true);
    Get.put<WishlistController>(WishlistController(), permanent: true);
  }
}

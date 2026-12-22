import 'package:get/get.dart';

import '../../modules/admin_module/bindings/admin_binding.dart';
import '../../modules/admin_module/views/admin_gate_view.dart';
import '../../modules/storefront_module/cart_module/bindings/cart_binding.dart';
import '../../modules/storefront_module/cart_module/views/cart_view.dart';
import '../../modules/storefront_module/category_module/bindings/category_binding.dart';
import '../../modules/storefront_module/category_module/views/category_view.dart';
import '../../modules/storefront_module/checkout_module/bindings/checkout_binding.dart';
import '../../modules/storefront_module/checkout_module/views/checkout_view.dart';
import '../../modules/storefront_module/custom_cake_module/bindings/custom_cake_binding.dart';
import '../../modules/storefront_module/custom_cake_module/views/custom_cake_view.dart';
import '../../modules/storefront_module/home_module/bindings/home_binding.dart';
import '../../modules/storefront_module/home_module/views/home_view.dart';
import '../../modules/storefront_module/order_confirmation_module/bindings/order_confirmation_binding.dart';
import '../../modules/storefront_module/order_confirmation_module/views/order_confirmation_view.dart';
import '../../modules/storefront_module/product_detail_module/bindings/product_detail_binding.dart';
import '../../modules/storefront_module/product_detail_module/views/product_detail_view.dart';

/// Named route registry matching shopify-custom storefront (no auth module per user request).
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String category = '/category';
  static const String product = '/products';
  static const String customCake = '/custom-cake';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/orders';
  static const String admin = '/admin';
}

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.home;

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: '${AppRoutes.category}/:slug',
      page: () => const CategoryView(),
      binding: CategoryBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: '${AppRoutes.product}/:slug',
      page: () => const ProductDetailView(),
      binding: ProductDetailBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.customCake,
      page: () => const CustomCakeView(),
      binding: CustomCakeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
      binding: CartBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: '${AppRoutes.orderConfirmation}/:orderNumber',
      page: () => const OrderConfirmationView(),
      binding: OrderConfirmationBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.admin,
      page: () => const AdminGateView(),
      binding: AdminBinding(),
      transition: Transition.fadeIn,
    ),
  ];
}

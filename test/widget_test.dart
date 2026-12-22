import 'package:butter_base/main.dart';
import 'package:butter_base/src/core/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('Butter Base home page renders cleanly on desktop',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ButterBaseApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Butter Base'), findsWidgets);
    expect(find.text('Shop by Category'), findsOneWidget);
    expect(find.text('Bestsellers'), findsOneWidget);
    expect(find.text('Cupcakes'), findsWidgets);
  });

  testWidgets('Category and Product Detail routes render cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ButterBaseApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    Get.toNamed('${AppRoutes.category}/cupcakes');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sort: Newest'), findsOneWidget);
    expect(find.textContaining('Strawberry Swirl Cupcake'), findsWidgets);

    Get.toNamed('${AppRoutes.product}/strawberry-swirl-cupcakes');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Add to Bag'), findsOneWidget);
    expect(find.text('You May Also Like'), findsOneWidget);
  });

  testWidgets('Custom Cake builder route renders cleanly', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ButterBaseApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    Get.toNamed(AppRoutes.customCake);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Design Your Dream Cake'), findsOneWidget);
    expect(find.text('Add Custom Cake to Bag'), findsOneWidget);
    expect(find.text('Send Quote on WhatsApp'), findsOneWidget);
  });

  testWidgets('Cart and Checkout routes render cleanly', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ButterBaseApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    Get.toNamed(AppRoutes.cart);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your Bag'), findsOneWidget);

    Get.toNamed(AppRoutes.checkout);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Contact & Delivery Details'), findsOneWidget);
    expect(find.text('Place Order'), findsOneWidget);
  });

  testWidgets('Admin panel renders dashboard and tabs cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ButterBaseApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    Get.toNamed(AppRoutes.admin);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ADMIN PANEL'), findsOneWidget);
    expect(find.text('Recent Orders'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
  });

  testWidgets('Wishlist, Occasion and Corporate routes render cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ButterBaseApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Shop by Occasion'), findsOneWidget);

    Get.toNamed(AppRoutes.wishlist);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your Wishlist'), findsOneWidget);

    Get.toNamed('${AppRoutes.occasions}/birthday');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Birthday Treats'), findsOneWidget);

    Get.toNamed(AppRoutes.corporate);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Corporate & Bulk Orders'), findsWidgets);
    expect(find.text('Request Quote'), findsOneWidget);
  });
}

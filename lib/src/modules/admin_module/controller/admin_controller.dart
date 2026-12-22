import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/category_model.dart';
import '../../../core/models/order_model.dart';
import '../../../core/models/product_model.dart';
import '../../../core/models/storefront_models.dart';
import '../../../core/routes/app_pages.dart';
import '../../../core/services/api_client/repository/i_api_repository.dart';
import '../../../core/services/api_client/repository/mock_bakery_repository.dart';
import '../../../core/services/firebase/firebase_storage_service.dart';

enum AdminTab {
  dashboard,
  products,
  categories,
  orders,
  inquiries,
  announcements,
  hero,
}

/// Centralized reactive state & CRUD controller for the Butter Base Admin Panel.
class AdminController extends GetxController {
  AdminController({this.initialTab = AdminTab.dashboard});

  final AdminTab initialTab;
  final IApiRepository _api = Get.find<IApiRepository>();
  final ImagePicker _picker = ImagePicker();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final isUploadingImage = false.obs;

  final activeTab = AdminTab.dashboard.obs;
  final isLoading = true.obs;

  final products = <ProductModel>[].obs;
  final categories = <CategoryModel>[].obs;
  final orders = <OrderModel>[].obs;
  final selectedOrder = Rxn<OrderModel>();
  final inquiries = <CorporateInquiryModel>[].obs;

  /// New orders that arrived while the panel was open (live alert badge).
  final newOrderCount = 0.obs;
  StreamSubscription<List<OrderModel>>? _orderSub;
  Set<String>? _knownOrderNumbers;

  // Filters
  final productSearch = ''.obs;
  final orderStatusFilter = 'all'.obs;

  // Announcement form state
  final announcementEnabled = true.obs;
  final announcementMessageCtrl = TextEditingController();
  final announcementDuration = 32.0.obs;

  // Hero form state
  final heroEnabled = true.obs;
  final heroEyebrowCtrl = TextEditingController();
  final heroTitleCtrl = TextEditingController();
  final heroSubtitleCtrl = TextEditingController();
  final heroCtaCtrl = TextEditingController();
  final heroPosterCtrl = TextEditingController();

  // Dashboard KPIs
  int get totalProducts => products.length;
  int get lowStockCount => products.where((p) => p.stock < 5).length;
  int get totalOrders => orders.length;
  int get pendingOrders => orders.where((o) => o.status == 'pending').length;
  double get paidRevenue => orders
      .where((o) => o.paymentStatus == 'paid')
      .fold(0, (sum, o) => sum + o.total);

  List<ProductModel> get filteredProducts {
    final q = productSearch.value.trim().toLowerCase();
    if (q.isEmpty) return products.toList();
    return products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q) ||
              p.categoryName.toLowerCase().contains(q),
        )
        .toList();
  }

  List<OrderModel> get filteredOrders {
    if (orderStatusFilter.value == 'all') return orders.toList();
    return orders.where((o) => o.status == orderStatusFilter.value).toList();
  }

  String get activeTitle {
    switch (activeTab.value) {
      case AdminTab.dashboard:
        return 'Dashboard';
      case AdminTab.products:
        return 'Products';
      case AdminTab.categories:
        return 'Categories';
      case AdminTab.orders:
        return selectedOrder.value == null ? 'Orders' : 'Order Detail';
      case AdminTab.inquiries:
        return 'Corporate Inquiries';
      case AdminTab.announcements:
        return 'Announcement Bar';
      case AdminTab.hero:
        return 'Homepage Banner';
    }
  }

  @override
  void onInit() {
    super.onInit();
    activeTab.value = initialTab;
    loadAll();
    _watchNewOrders();
  }

  /// Listens for orders in real time and alerts the admin about new ones.
  void _watchNewOrders() {
    _orderSub = _api.watchOrders().listen((latest) {
      final numbers = latest.map((o) => o.orderNumber).toSet();
      final known = _knownOrderNumbers;
      _knownOrderNumbers = {...?known, ...numbers};
      if (known == null) return; // first snapshot = existing orders
      final fresh = latest.where((o) => !known.contains(o.orderNumber)).toList();
      if (fresh.isEmpty) {
        // Status changes etc.: refresh rows in place.
        for (final o in latest) {
          final i = orders.indexWhere((x) => x.orderNumber == o.orderNumber);
          if (i >= 0) orders[i] = o;
        }
        return;
      }
      orders.insertAll(0, fresh);
      newOrderCount.value += fresh.length;
      final o = fresh.first;
      Get.snackbar(
        '🛎️ New order ${o.orderNumber}',
        '${o.customerName} • ${o.deliveryDate} ${o.deliverySlot}'.trim(),
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 8),
        margin: const EdgeInsets.all(16),
        maxWidth: 460,
        backgroundColor: AppColors.espresso,
        colorText: AppColors.textOnDark,
        mainButton: TextButton(
          onPressed: () {
            Get.closeCurrentSnackbar();
            selectTab(AdminTab.orders);
          },
          child: const Text('View'),
        ),
      );
    }, onError: (_) {});
  }

  Future<void> loadInquiries() async {
    try {
      inquiries.assignAll(await _api.getCorporateInquiries());
    } catch (_) {}
  }

  Future<void> setInquiryStatus(CorporateInquiryModel inq, String status) async {
    await _api.updateCorporateInquiryStatus(inq.id, status);
    await loadInquiries();
  }

  Future<void> whatsappInquiry(CorporateInquiryModel inq) => _openWhatsApp(
        inq.phone,
        'Assalam-o-Alaikum ${inq.contactName}! Thank you for your corporate order request (${inq.company}) at Butter Base. ',
      );

  Future<void> loadAll() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _api.getAllProducts(),
        _api.getCategories(),
        _api.getOrders(),
        _api.getAnnouncement(),
        _api.getHeroSettings(),
      ]);

      products.assignAll(results[0] as List<ProductModel>);
      categories.assignAll(results[1] as List<CategoryModel>);
      orders.assignAll(results[2] as List<OrderModel>);

      final ann = results[3] as AnnouncementModel;
      announcementEnabled.value = ann.enabled;
      announcementMessageCtrl.text = ann.message;
      announcementDuration.value = ann.durationSeconds.toDouble();

      final h = results[4] as HeroSettingModel;
      heroEnabled.value = h.enabled;
      heroEyebrowCtrl.text = h.eyebrow;
      heroTitleCtrl.text = h.title;
      heroSubtitleCtrl.text = h.subtitle;
      heroCtaCtrl.text = h.ctaLabel;
      heroPosterCtrl.text = h.posterUrl;
    } finally {
      isLoading.value = false;
    }
  }

  void selectTab(AdminTab tab) {
    activeTab.value = tab;
    if (tab == AdminTab.orders) newOrderCount.value = 0;
    if (tab == AdminTab.inquiries) loadInquiries();
    if (tab != AdminTab.orders) {
      selectedOrder.value = null;
    }
  }

  void openOrderDetail(OrderModel order) {
    selectedOrder.value = order;
    activeTab.value = AdminTab.orders;
  }

  void closeOrderDetail() => selectedOrder.value = null;

  void openDrawer() => scaffoldKey.currentState?.openDrawer();

  void viewStorefront() => Get.offAllNamed(AppRoutes.home);

  void _toast(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      maxWidth: 420,
      margin: const EdgeInsets.all(16),
      backgroundColor: AppColors.espresso,
      colorText: AppColors.textOnDark,
      duration: const Duration(seconds: 2),
    );
  }

  // Product CRUD
  Future<String?> pickAndUploadImage(String folder) async {
    if (!AppConstants.useFirebase) {
      _toast(
        'Enable Firebase first',
        'Set AppConstants.useFirebase = true after enabling Firestore & Storage in Firebase Console.',
      );
      return null;
    }
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (file == null) return null;
      isUploadingImage.value = true;
      final bytes = await file.readAsBytes();
      final url = await FirebaseStorageService().uploadImage(
        folder: folder,
        fileName: file.name,
        bytes: bytes,
      );
      _toast('Uploaded', 'Photo uploaded to Firebase Storage');
      return url;
    } catch (e) {
      _toast('Upload failed', '$e');
      return null;
    } finally {
      isUploadingImage.value = false;
    }
  }

  Future<void> seedStarterCatalog() async {
    final seed = MockBakeryRepository();
    isLoading.value = true;
    try {
      final cats = await seed.getCategories();
      final prods = await seed.getAllProducts();
      final ann = await seed.getAnnouncement();
      final hero = await seed.getHeroSettings();
      for (final c in cats) {
        await _api.saveCategory(c);
      }
      for (final p in prods) {
        await _api.saveProduct(p);
      }
      await _api.saveAnnouncement(ann);
      await _api.saveHeroSettings(hero);
      await loadAll();
      _toast('Seeded!', '6 categories, ${prods.length} products & settings saved to Firestore.');
    } catch (e) {
      _toast('Seed failed', '$e');
      isLoading.value = false;
    }
  }

  Future<void> saveProduct(ProductModel product) async {
    await _api.saveProduct(product);
    products.assignAll(await _api.getAllProducts());
    _toast('Saved', '${product.name} updated successfully');
  }

  Future<void> deleteProduct(ProductModel product) async {
    await _api.deleteProduct(product.id);
    products.assignAll(await _api.getAllProducts());
    _toast('Deleted', '${product.name} removed');
  }

  // Category CRUD
  final isImporting = false.obs;

  /// Copies the built-in sample menu (categories + products) into Firestore.
  /// Existing documents with the same IDs are overwritten; others are kept.
  Future<void> importSampleMenu() async {
    if (isImporting.value) return;
    isImporting.value = true;
    try {
      final sample = MockBakeryRepository();
      final cats = await sample.getCategories();
      final prods = await sample.getAllProducts();
      for (final c in cats) {
        await _api.saveCategory(c);
      }
      for (final p in prods) {
        await _api.saveProduct(p);
      }
      categories.assignAll(await _api.getCategories());
      products.assignAll(await _api.getAllProducts());
      _toast('Imported',
          '${cats.length} categories and ${prods.length} products added. Edit prices & photos as needed.');
    } catch (e) {
      _toast('Import failed', '$e');
    } finally {
      isImporting.value = false;
    }
  }

  Future<void> saveCategory(CategoryModel category) async {
    await _api.saveCategory(category);
    categories.assignAll(await _api.getCategories());
    _toast('Saved', '${category.name} category updated');
  }

  Future<void> deleteCategory(CategoryModel category) async {
    await _api.deleteCategory(category.id);
    categories.assignAll(await _api.getCategories());
    _toast('Deleted', '${category.name} removed');
  }

  // Order updates
  Future<void> updateOrderStatus(
    OrderModel order, {
    String? status,
    String? paymentStatus,
  }) async {
    final updated = await _api.updateOrderStatus(
      order.orderNumber,
      status: status,
      paymentStatus: paymentStatus,
    );
    orders.assignAll(await _api.getOrders());
    if (selectedOrder.value?.orderNumber == updated.orderNumber) {
      selectedOrder.value = updated;
    }
    _toast('Order updated', '${order.orderNumber} saved');
  }

  /// Ready-to-send customer message for the order's current status.
  static String statusMessage(OrderModel o) {
    final name = o.customerName.split(' ').first;
    final when = o.deliveryDate.isEmpty ? '' : ' on ${o.deliveryDate} (${o.deliverySlot})';
    switch (o.status) {
      case 'confirmed':
        return 'Assalam-o-Alaikum $name! ✅ Your Butter Base order ${o.orderNumber} is confirmed and will be delivered$when. Total: Rs. ${o.total.round()}.';
      case 'baking':
        return 'Hi $name! 🧁 Your order ${o.orderNumber} is in the oven right now. We will update you when it is out for delivery.';
      case 'delivered':
        return 'Hi $name! 🎉 Your order ${o.orderNumber} has been delivered. We hope you love it — a review on Instagram ${AppConstants.instagramHandle} would mean a lot!';
      case 'cancelled':
        return 'Hi $name, your Butter Base order ${o.orderNumber} has been cancelled. Please reply here if you have any questions.';
      default:
        return 'Assalam-o-Alaikum $name! Thank you for ordering from Butter Base. We received your order ${o.orderNumber}$when and will confirm it shortly.';
    }
  }

  Future<void> whatsappCustomer(OrderModel order) =>
      _openWhatsApp(order.phone, statusMessage(order));

  Future<void> _openWhatsApp(String phone, String text) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final intl = digits.startsWith('0') ? '92${digits.substring(1)}' : digits;
    final uri = Uri.parse('https://wa.me/$intl?text=${Uri.encodeComponent(text)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // Announcement & Hero
  Future<void> saveAnnouncement() async {
    await _api.saveAnnouncement(
      AnnouncementModel(
        enabled: announcementEnabled.value,
        message: announcementMessageCtrl.text.trim(),
        durationSeconds: announcementDuration.value.round(),
      ),
    );
    _toast('Saved', 'Announcement bar updated on storefront');
  }

  Future<void> saveHero() async {
    await _api.saveHeroSettings(
      HeroSettingModel(
        enabled: heroEnabled.value,
        posterUrl: heroPosterCtrl.text.trim().isEmpty
            ? 'assets/images/hero_bakery.jpg'
            : heroPosterCtrl.text.trim(),
        eyebrow: heroEyebrowCtrl.text.trim(),
        title: heroTitleCtrl.text.trim(),
        subtitle: heroSubtitleCtrl.text.trim(),
        ctaLabel: heroCtaCtrl.text.trim().isEmpty
            ? AppConstants.heroEyebrow
            : heroCtaCtrl.text.trim(),
      ),
    );
    _toast('Saved', 'Homepage hero banner updated on storefront');
  }

  @override
  void onClose() {
    _orderSub?.cancel();
    announcementMessageCtrl.dispose();
    heroEyebrowCtrl.dispose();
    heroTitleCtrl.dispose();
    heroSubtitleCtrl.dispose();
    heroCtaCtrl.dispose();
    heroPosterCtrl.dispose();
    super.onClose();
  }
}

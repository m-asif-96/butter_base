import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/common/main_app_controller/cart_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/category_model.dart';
import '../../../../core/models/product_model.dart';
import '../../../../core/models/storefront_models.dart';
import '../../../../core/routes/app_pages.dart';
import '../../../../core/services/api_client/repository/i_api_repository.dart';
import '../../../../core/utils/formatters.dart';
import '../models/custom_cake_models.dart';

/// State, pricing calculation, photo selection & submission for Customize Cake builder.
class CustomCakeController extends GetxController {
  final IApiRepository _api = Get.find<IApiRepository>();
  final CartController _cart = Get.find<CartController>();
  final ImagePicker _picker = ImagePicker();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final scrollController = ScrollController();

  final messageController = TextEditingController();
  final notesController = TextEditingController();

  final isLoading = true.obs;
  final announcement = Rxn<AnnouncementModel>();
  final categories = <CategoryModel>[].obs;

  // Selections
  final selectedWeightIndex = 1.obs; // Default 2 Pound
  final selectedShape = CakeCatalog.shapes.first.obs;
  final selectedSponge = CakeCatalog.sponges.first.obs;
  final selectedFilling = CakeCatalog.fillings.first.obs;
  final selectedFrosting = CakeCatalog.frostings.first.obs;
  final selectedColor = CakeCatalog.colors.first.obs;
  final selectedAddOnIds = <String>{}.obs;

  final isDelivery = true.obs;
  final deliveryDate = DateTime.now().add(const Duration(days: 2)).obs;
  final selectedTimeSlot = CakeCatalog.timeSlots.first.obs;
  final cakeMessagePreview = ''.obs;

  // Reference photo (kept in memory; ready for Firebase Storage upload in Step 6)
  final referenceImageBytes = Rxn<Uint8List>();
  final referenceImageName = ''.obs;

  CakeWeightOption get currentWeight =>
      CakeCatalog.weights[selectedWeightIndex.value];

  double get fondantExtra =>
      selectedFrosting.value.toLowerCase().contains('fondant') ? 1200 : 0;

  double get addOnsTotal => CakeCatalog.addOns
      .where((a) => selectedAddOnIds.contains(a.id))
      .fold(0, (sum, a) => sum + a.price);

  double get estimatedTotal =>
      currentWeight.basePrice + fondantExtra + addOnsTotal;

  List<String> get selectedAddOnLabels => CakeCatalog.addOns
      .where((a) => selectedAddOnIds.contains(a.id))
      .map((a) => a.label)
      .toList();

  @override
  void onInit() {
    super.onInit();
    messageController.addListener(() {
      cakeMessagePreview.value = messageController.text.trim();
    });
    _loadHeaderData();
  }

  Future<void> _loadHeaderData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _api.getAnnouncement(),
        _api.getCategories(),
      ]);
      announcement.value = results[0] as AnnouncementModel;
      categories.assignAll(results[1] as List<CategoryModel>);
    } finally {
      isLoading.value = false;
    }
  }

  void selectWeight(int index) => selectedWeightIndex.value = index;
  void selectShape(String shape) => selectedShape.value = shape;
  void selectSponge(String sponge) => selectedSponge.value = sponge;
  void selectFilling(String filling) => selectedFilling.value = filling;
  void selectFrosting(String frosting) => selectedFrosting.value = frosting;
  void selectColor(CakeColorOption color) => selectedColor.value = color;
  void setFulfillment(bool delivery) => isDelivery.value = delivery;
  void selectTimeSlot(String slot) => selectedTimeSlot.value = slot;

  void toggleAddOn(String id) {
    if (selectedAddOnIds.contains(id)) {
      selectedAddOnIds.remove(id);
    } else {
      selectedAddOnIds.add(id);
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final earliest = DateTime.now().add(const Duration(days: 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: deliveryDate.value.isBefore(earliest)
          ? earliest
          : deliveryDate.value,
      firstDate: earliest,
      lastDate: DateTime.now().add(const Duration(days: 120)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.cocoa,
              onPrimary: Colors.white,
              secondary: AppColors.butterYellow,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      deliveryDate.value = picked;
    }
  }

  Future<void> pickReferencePhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      referenceImageBytes.value = bytes;
      referenceImageName.value = file.name;
    } catch (_) {
      Get.snackbar(
        'Photo not selected',
        'Could not open gallery. You can also send your photo on WhatsApp.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.espresso,
        colorText: AppColors.textOnDark,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void removeReferencePhoto() {
    referenceImageBytes.value = null;
    referenceImageName.value = '';
  }

  String buildSummaryNote() {
    final parts = <String>[
      '${currentWeight.label}, ${selectedShape.value}',
      'Sponge: ${selectedSponge.value}',
      'Filling: ${selectedFilling.value}',
      'Finish: ${selectedFrosting.value}',
      'Color: ${selectedColor.value.label}',
      if (cakeMessagePreview.value.isNotEmpty)
        'Message: "${cakeMessagePreview.value}"',
      if (selectedAddOnLabels.isNotEmpty)
        'Add-ons: ${selectedAddOnLabels.join(', ')}',
      '${isDelivery.value ? 'Delivery' : 'Pickup'}: ${AppFormatters.shortDate(deliveryDate.value)} (${selectedTimeSlot.value})',
      if (referenceImageName.value.isNotEmpty)
        'Ref photo: ${referenceImageName.value}',
      if (notesController.text.trim().isNotEmpty)
        'Notes: ${notesController.text.trim()}',
    ];
    return parts.join(' • ');
  }

  void addCustomCakeToCart() {
    final customProduct = ProductModel(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      categoryId: 'cat-custom-cakes',
      categorySlug: 'custom-cakes',
      categoryName: 'Custom Cakes',
      name: 'Custom Cake (${currentWeight.label} ${selectedSponge.value})',
      slug: 'custom-cake-order',
      sku: 'BB-CUS-BUILD',
      price: estimatedTotal,
      stock: 10,
      imageUrl: 'assets/images/cat_custom_cakes.jpg',
      description: buildSummaryNote(),
      servings: currentWeight.servings,
    );

    _cart.addItem(customProduct, qty: 1, customNote: buildSummaryNote());
  }

  Future<void> sendQuoteOnWhatsApp() async {
    final msg = StringBuffer()
      ..writeln('Hi Butter Base! I designed a Custom Cake:')
      ..writeln('• Size: ${currentWeight.label} (${currentWeight.servings})')
      ..writeln('• Shape: ${selectedShape.value}')
      ..writeln('• Sponge: ${selectedSponge.value}')
      ..writeln('• Filling: ${selectedFilling.value}')
      ..writeln('• Frosting: ${selectedFrosting.value}')
      ..writeln('• Color/Theme: ${selectedColor.value.label}');
    if (cakeMessagePreview.value.isNotEmpty) {
      msg.writeln('• Cake Message: "${cakeMessagePreview.value}"');
    }
    if (selectedAddOnLabels.isNotEmpty) {
      msg.writeln('• Add-ons: ${selectedAddOnLabels.join(', ')}');
    }
    msg.writeln(
      '• ${isDelivery.value ? 'Delivery' : 'Pickup'}: ${AppFormatters.shortDate(deliveryDate.value)} (${selectedTimeSlot.value})',
    );
    if (referenceImageName.value.isNotEmpty) {
      msg.writeln('• Reference Photo: ${referenceImageName.value} (will attach here)');
    }
    if (notesController.text.trim().isNotEmpty) {
      msg.writeln('• Notes: ${notesController.text.trim()}');
    }
    msg.writeln('• Estimated Price: ${AppFormatters.price(estimatedTotal)}');

    final uri = Uri.parse(AppConstants.whatsappUrl(msg.toString()));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void openMenu() => scaffoldKey.currentState?.openDrawer();

  void scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void goToHome() => Get.offAllNamed(AppRoutes.home);

  void goToCategory(CategoryModel category) =>
      Get.toNamed('${AppRoutes.category}/${category.slug}', arguments: category);

  void goToCart() => Get.toNamed(AppRoutes.cart);

  @override
  void onClose() {
    scrollController.dispose();
    messageController.dispose();
    notesController.dispose();
    super.onClose();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_endpoints.dart';
import '../../models/category_model.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../models/storefront_models.dart';
import '../api_client/repository/i_api_repository.dart';

/// Real Cloud Firestore implementation of [IApiRepository].
/// Activate by running `flutterfire configure`, initializing Firebase in `main.dart`,
/// and flipping `AppConstants.useFirebase = true` in `InitialBinding`.
class FirebaseBakeryRepository implements IApiRepository {
  FirebaseBakeryRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection(AppEndpoints.categoriesCollection);
  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection(AppEndpoints.productsCollection);
  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(AppEndpoints.ordersCollection);
  CollectionReference<Map<String, dynamic>> get _announcements =>
      _db.collection(AppEndpoints.announcementsCollection);
  CollectionReference<Map<String, dynamic>> get _heroSettings =>
      _db.collection(AppEndpoints.heroSettingsCollection);
  CollectionReference<Map<String, dynamic>> get _recentPurchases =>
      _db.collection('recent_purchases');
  CollectionReference<Map<String, dynamic>> get _reviews =>
      _db.collection(AppEndpoints.reviewsCollection);

  @override
  Future<AnnouncementModel> getAnnouncement() async {
    final doc = await _announcements.doc('default').get();
    final data = doc.data();
    if (data == null) {
      return const AnnouncementModel(
        enabled: true,
        message: AppConstants.defaultAnnouncement,
        durationSeconds: 32,
      );
    }
    return AnnouncementModel(
      enabled: data['enabled'] as bool? ?? true,
      message: data['message']?.toString() ?? AppConstants.defaultAnnouncement,
      durationSeconds: (data['durationSeconds'] as num?)?.toInt() ?? 32,
    );
  }

  @override
  Future<AnnouncementModel> saveAnnouncement(
    AnnouncementModel announcement,
  ) async {
    await _announcements.doc('default').set({
      'enabled': announcement.enabled,
      'message': announcement.message,
      'durationSeconds': announcement.durationSeconds,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return announcement;
  }

  @override
  Future<HeroSettingModel> getHeroSettings() async {
    final doc = await _heroSettings.doc('default').get();
    final data = doc.data();
    if (data == null) {
      return const HeroSettingModel(
        enabled: true,
        posterUrl: 'assets/images/hero_bakery.jpg',
        eyebrow: AppConstants.heroEyebrow,
        title: AppConstants.heroTitle,
        subtitle: AppConstants.heroSubtitle,
        ctaLabel: 'Explore Fresh Treats',
      );
    }
    return HeroSettingModel(
      enabled: data['enabled'] as bool? ?? true,
      posterUrl: data['posterUrl']?.toString() ?? 'assets/images/hero_bakery.jpg',
      videoUrl: data['videoUrl']?.toString(),
      eyebrow: data['eyebrow']?.toString() ?? AppConstants.heroEyebrow,
      title: data['title']?.toString() ?? AppConstants.heroTitle,
      subtitle: data['subtitle']?.toString() ?? AppConstants.heroSubtitle,
      ctaLabel: data['ctaLabel']?.toString() ?? 'Explore Fresh Treats',
    );
  }

  @override
  Future<HeroSettingModel> saveHeroSettings(HeroSettingModel hero) async {
    await _heroSettings.doc('default').set({
      'enabled': hero.enabled,
      'posterUrl': hero.posterUrl,
      'videoUrl': hero.videoUrl,
      'eyebrow': hero.eyebrow,
      'title': hero.title,
      'subtitle': hero.subtitle,
      'ctaLabel': hero.ctaLabel,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return hero;
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final snap = await _categories.orderBy('sortOrder').get();
    return snap.docs
        .map((d) => CategoryModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  @override
  Future<CategoryModel> saveCategory(CategoryModel category) async {
    await _categories.doc(category.id).set(category.toMap());
    return category;
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    await _categories.doc(categoryId).delete();
  }

  @override
  Future<List<ProductModel>> getAllProducts() async {
    final snap = await _products.get();
    return snap.docs
        .map((d) => ProductModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  @override
  Future<List<ProductModel>> getNewArrivals({int limit = 8}) async {
    final snap = await _products
        .where('isNewArrival', isEqualTo: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((d) => ProductModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts({int limit = 8}) async {
    final snap = await _products
        .where('isFeatured', isEqualTo: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((d) => ProductModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(
    String categorySlug, {
    String sort = 'newest',
  }) async {
    final snap = await _products
        .where('categorySlug', isEqualTo: categorySlug)
        .get();
    final list = snap.docs
        .map((d) => ProductModel.fromMap(d.data(), id: d.id))
        .toList();
    if (sort == 'price_asc') {
      list.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
    } else if (sort == 'price_desc') {
      list.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
    }
    return list;
  }

  @override
  Future<ProductModel?> getProductBySlug(String slug) async {
    final snap = await _products.where('slug', isEqualTo: slug).limit(1).get();
    if (snap.docs.isEmpty) return null;
    final d = snap.docs.first;
    return ProductModel.fromMap(d.data(), id: d.id);
  }

  @override
  Future<List<ProductModel>> getRelatedProducts(
    ProductModel product, {
    int limit = 4,
  }) async {
    // Same category first ("You may also like").
    final snap = await _products
        .where('categorySlug', isEqualTo: product.categorySlug)
        .limit(limit + 1)
        .get();
    return snap.docs
        .map((d) => ProductModel.fromMap(d.data(), id: d.id))
        .where((p) => p.id != product.id)
        .take(limit)
        .toList();
  }

  @override
  Future<List<ProductModel>> getProductsByOccasion(String occasionSlug) async {
    final snap =
        await _products.where('occasions', arrayContains: occasionSlug).get();
    return snap.docs
        .map((d) => ProductModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  @override
  Future<List<ProductModel>> getProductsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    // Firestore `whereIn` accepts at most 30 values per query.
    final out = <ProductModel>[];
    for (var i = 0; i < ids.length; i += 30) {
      final chunk = ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30);
      final snap =
          await _products.where(FieldPath.documentId, whereIn: chunk).get();
      out.addAll(snap.docs.map((d) => ProductModel.fromMap(d.data(), id: d.id)));
    }
    return out;
  }

  CollectionReference<Map<String, dynamic>> get _inquiries =>
      _db.collection(AppEndpoints.corporateInquiriesCollection);

  @override
  Stream<List<OrderModel>> watchOrders({int limit = 50}) => _orders
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map((d) => OrderModel.fromMap(d.data())).toList());

  @override
  Future<void> submitCorporateInquiry(CorporateInquiryModel inquiry) async {
    await _inquiries.add(inquiry.toMap());
  }

  @override
  Future<List<CorporateInquiryModel>> getCorporateInquiries() async {
    final snap = await _inquiries.orderBy('createdAt', descending: true).get();
    return snap.docs
        .map((d) => CorporateInquiryModel.fromMap(d.data(), id: d.id))
        .toList();
  }

  @override
  Future<void> updateCorporateInquiryStatus(String id, String status) =>
      _inquiries.doc(id).update({'status': status});

  @override
  Future<ProductModel> saveProduct(ProductModel product) async {
    await _products.doc(product.id).set(product.toMap());
    return product;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _products.doc(productId).delete();
  }

  @override
  Future<List<CustomerReviewModel>> getReviews() async {
    final snap = await _reviews.get();
    return snap.docs.map((d) {
      final m = d.data();
      return CustomerReviewModel(
        id: d.id,
        customerName: m['customerName']?.toString() ?? '',
        initials: m['initials']?.toString() ?? '',
        city: m['city']?.toString() ?? '',
        productName: m['productName']?.toString() ?? '',
        productImageUrl: m['productImageUrl']?.toString() ?? '',
        title: m['title']?.toString() ?? '',
        quote: m['quote']?.toString() ?? '',
        rating: (m['rating'] as num?)?.toInt() ?? 5,
      );
    }).toList();
  }

  @override
  Future<List<RecentPurchaseModel>> getRecentPurchases() async {
    // Reads a separate public collection that holds only first name, city and
    // product — never phone or address (orders are not listable by guests).
    final snap = await _recentPurchases
        .orderBy('createdAt', descending: true)
        .limit(8)
        .get();
    return snap.docs.map((d) {
      final m = d.data();
      return RecentPurchaseModel(
        firstName: m['firstName']?.toString() ?? '',
        city: m['city']?.toString() ?? '',
        productName: m['productName']?.toString() ?? '',
        productSlug: '',
        imageUrl: m['imageUrl']?.toString() ?? '',
      );
    }).toList();
  }

  @override
  Future<OrderModel> placeOrder(OrderModel order) async {
    await _orders.doc(order.orderNumber).set(order.toMap());
    if (order.purchasePopupConsent && order.items.isNotEmpty) {
      final first = order.items.first;
      try {
        await _recentPurchases.doc(order.orderNumber).set({
          'firstName': order.customerName.split(' ').first,
          'city': order.city,
          'productName': first.nameSnapshot,
          'imageUrl': first.imageUrl,
          'createdAt': order.createdAt.toIso8601String(),
        });
      } catch (_) {
        // Popup data is optional; never fail the order because of it.
      }
    }
    return order;
  }

  @override
  Future<OrderModel?> getOrderByNumber(String orderNumber) async {
    final doc = await _orders.doc(orderNumber).get();
    final data = doc.data();
    if (data == null) return null;
    return OrderModel.fromMap(data);
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final snap = await _orders.orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => OrderModel.fromMap(d.data())).toList();
  }

  @override
  Future<OrderModel> updateOrderStatus(
    String orderNumber, {
    String? status,
    String? paymentStatus,
  }) async {
    final updates = <String, dynamic>{};
    if (status != null) updates['status'] = status;
    if (paymentStatus != null) updates['paymentStatus'] = paymentStatus;
    await _orders.doc(orderNumber).update(updates);
    final updated = await getOrderByNumber(orderNumber);
    if (updated == null) throw StateError('Order $orderNumber not found');
    return updated;
  }
}

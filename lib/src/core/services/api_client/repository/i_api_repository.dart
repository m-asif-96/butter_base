import '../../../models/category_model.dart';
import '../../../models/order_model.dart';
import '../../../models/product_model.dart';
import '../../../models/storefront_models.dart';

/// Abstract repository matching rules/ARCHITECTURE.md.
/// Controllers ONLY depend on this interface — never directly on Firestore/Dio.
abstract class IApiRepository {
  Future<AnnouncementModel> getAnnouncement();
  Future<HeroSettingModel> getHeroSettings();
  Future<List<CategoryModel>> getCategories();
  Future<List<ProductModel>> getNewArrivals({int limit = 8});
  Future<List<ProductModel>> getFeaturedProducts({int limit = 8});
  Future<List<ProductModel>> getProductsByCategory(
    String categorySlug, {
    String sort = 'newest',
  });
  Future<ProductModel?> getProductBySlug(String slug);
  Future<List<ProductModel>> getRelatedProducts(ProductModel product,
      {int limit = 4});
  Future<List<ProductModel>> getProductsByOccasion(String occasionSlug);
  Future<List<ProductModel>> getProductsByIds(List<String> ids);
  Future<List<CustomerReviewModel>> getReviews();
  Future<List<RecentPurchaseModel>> getRecentPurchases();

  // Orders
  Future<OrderModel> placeOrder(OrderModel order);
  Future<OrderModel?> getOrderByNumber(String orderNumber);
  Future<List<OrderModel>> getOrders();

  /// Live stream of the latest orders (admin new-order alerts).
  Stream<List<OrderModel>> watchOrders({int limit = 50});

  // Corporate / bulk inquiries
  Future<void> submitCorporateInquiry(CorporateInquiryModel inquiry);
  Future<List<CorporateInquiryModel>> getCorporateInquiries();
  Future<void> updateCorporateInquiryStatus(String id, String status);

  // Admin CRUD & Settings (Firestore-ready)
  Future<List<ProductModel>> getAllProducts();
  Future<ProductModel> saveProduct(ProductModel product);
  Future<void> deleteProduct(String productId);
  Future<CategoryModel> saveCategory(CategoryModel category);
  Future<void> deleteCategory(String categoryId);
  Future<OrderModel> updateOrderStatus(
    String orderNumber, {
    String? status,
    String? paymentStatus,
  });
  Future<AnnouncementModel> saveAnnouncement(AnnouncementModel announcement);
  Future<HeroSettingModel> saveHeroSettings(HeroSettingModel hero);
}

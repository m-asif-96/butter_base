/// Firebase collection names, Storage folders, and future REST endpoints.
/// Keeps every backend path in a single place per ARCHITECTURE.md.
class AppEndpoints {
  AppEndpoints._();

  // Firestore Collections
  static const String categoriesCollection = 'categories';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String announcementsCollection = 'announcements';
  static const String heroSettingsCollection = 'hero_settings';
  static const String reviewsCollection = 'reviews';
  static const String customCakeRequestsCollection = 'custom_cake_requests';
  static const String corporateInquiriesCollection = 'corporate_inquiries';

  // Firebase Storage Buckets / Folders
  static const String storageProducts = 'products';
  static const String storageCategories = 'categories';
  static const String storageHero = 'hero';
  static const String storageCustomCakes = 'custom_cakes';
}

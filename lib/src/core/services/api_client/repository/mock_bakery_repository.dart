import '../../../constants/app_constants.dart';
import '../../../models/category_model.dart';
import '../../../models/order_model.dart';
import '../../../models/product_model.dart';
import '../../../models/storefront_models.dart';
import 'i_api_repository.dart';

/// Local seeded bakery repository used until Firebase is configured.
/// All image paths work identically with Firebase Storage https:// URLs later.
class MockBakeryRepository implements IApiRepository {
  AnnouncementModel _announcement = const AnnouncementModel(
    enabled: true,
    message: AppConstants.defaultAnnouncement,
    durationSeconds: 32,
  );

  HeroSettingModel _heroSetting = const HeroSettingModel(
    enabled: true,
    posterUrl: 'assets/images/hero_bakery.jpg',
    eyebrow: AppConstants.heroEyebrow,
    title: AppConstants.heroTitle,
    subtitle: AppConstants.heroSubtitle,
    ctaLabel: 'Explore Fresh Treats',
    heightFactor: 0.72,
  );

  final List<OrderModel> _orders = [
    OrderModel(
      orderNumber: 'BB-2026-1042',
      customerName: 'Ayesha Khan',
      email: 'ayesha@example.com',
      phone: '0300-4455667',
      address: 'House 14, Block C, Gulberg III',
      city: 'Lahore',
      deliveryNote: 'Deliver before 6 PM',
      paymentMethod: 'cod',
      paymentStatus: 'unpaid',
      status: 'pending',
      purchasePopupConsent: true,
      items: const [
        OrderItemModel(
          productId: 'p-1',
          nameSnapshot: 'Strawberry Swirl Cupcake Box (6 pcs)',
          priceSnapshot: 1590,
          quantity: 2,
          imageUrl: 'assets/images/cat_cupcakes.jpg',
          customNote: 'Pastel pink ribbon please',
        ),
      ],
      subtotal: 3180,
      deliveryFee: 250,
      total: 3430,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    OrderModel(
      orderNumber: 'BB-2026-1041',
      customerName: 'Hina Malik',
      email: 'hina@example.com',
      phone: '0321-9988776',
      address: 'Street 7, F-10/3',
      city: 'Islamabad',
      paymentMethod: 'bank',
      paymentStatus: 'paid',
      status: 'baking',
      items: const [
        OrderItemModel(
          productId: 'p-4',
          nameSnapshot: 'Vintage Ruffle Custom Cake',
          priceSnapshot: 5500,
          quantity: 1,
          imageUrl: 'assets/images/cat_custom_cakes.jpg',
          customNote: '2 Pound • Butter Yellow • "Happy Birthday Sara!"',
        ),
      ],
      subtotal: 5500,
      deliveryFee: 0,
      total: 5500,
      createdAt: DateTime.now().subtract(const Duration(hours: 7)),
    ),
  ];
  static final List<CategoryModel> _categories = [
    const CategoryModel(
      id: 'cat-cupcakes',
      name: 'Cupcakes',
      slug: 'cupcakes',
      imageUrl: 'assets/images/cat_cupcakes.jpg',
      description: 'Fluffy butter sponges crowned with swirled buttercream.',
      sortOrder: 1,
    ),
    const CategoryModel(
      id: 'cat-brownies',
      name: 'Brownies',
      slug: 'brownies',
      imageUrl: 'assets/images/cat_brownies.jpg',
      description: 'Rich dark-chocolate crinkle-top fudgy squares.',
      sortOrder: 2,
    ),
    const CategoryModel(
      id: 'cat-cakes',
      name: 'Cakes',
      slug: 'cakes',
      imageUrl: 'assets/images/cat_cakes.jpg',
      description: 'Layered celebration cakes frosted with real butter.',
      sortOrder: 3,
    ),
    const CategoryModel(
      id: 'cat-custom-cakes',
      name: 'Custom Cakes',
      slug: 'custom-cakes',
      imageUrl: 'assets/images/cat_custom_cakes.jpg',
      description: 'Bespoke themes, flavors & hand-piped designs made for you.',
      sortOrder: 4,
    ),
    const CategoryModel(
      id: 'cat-cookies',
      name: 'Cookies',
      slug: 'cookies',
      imageUrl: 'assets/images/cat_cookies.jpg',
      description: 'Golden-edged, soft-centered chunk cookies baked warm.',
      sortOrder: 5,
    ),
    const CategoryModel(
      id: 'cat-desserts',
      name: 'Desserts',
      slug: 'desserts',
      imageUrl: 'assets/images/cat_desserts.jpg',
      description: 'Cheesecake cups, mousse jars & mini signature tarts.',
      sortOrder: 6,
    ),
  ];

  static final List<ProductModel> _products = [
    // Cupcakes
    const ProductModel(
      id: 'p-1',
      categoryId: 'cat-cupcakes',
      categorySlug: 'cupcakes',
      categoryName: 'Cupcakes',
      name: 'Strawberry Swirl Cupcake Box (6 pcs)',
      slug: 'strawberry-swirl-cupcakes',
      sku: 'BB-CUP-01',
      price: 1850,
      salePrice: 1590,
      stock: 18,
      imageUrl: 'assets/images/cat_cupcakes.jpg',
      description:
          'Six moist vanilla bean cupcakes topped with silky strawberry buttercream and glossy cherry finish. Baked fresh every morning.',
      isFeatured: true,
      isNewArrival: true,
      rating: 5.0,
      reviewCount: 42,
      servings: 'Box of 6',
    ),
    // Brownies
    const ProductModel(
      id: 'p-2',
      categoryId: 'cat-brownies',
      categorySlug: 'brownies',
      categoryName: 'Brownies',
      name: 'Signature Fudge Brownie Box (6 pcs)',
      slug: 'signature-fudge-brownies',
      sku: 'BB-BRW-01',
      price: 1650,
      stock: 22,
      imageUrl: 'assets/images/cat_brownies.jpg',
      description:
          'Crackly-top Belgian dark chocolate brownies with gooey centers, drizzled with silky chocolate ganache and a pinch of flaky sea salt.',
      isFeatured: true,
      isNewArrival: true,
      rating: 4.9,
      reviewCount: 58,
      servings: 'Box of 6',
    ),
    // Cakes
    const ProductModel(
      id: 'p-3',
      categoryId: 'cat-cakes',
      categorySlug: 'cakes',
      categoryName: 'Cakes',
      name: 'Salted Caramel Buttercream Cake',
      slug: 'salted-caramel-buttercream-cake',
      sku: 'BB-CAK-01',
      price: 4200,
      salePrice: 3690,
      stock: 9,
      imageUrl: 'assets/images/cat_cakes.jpg',
      description:
          'Two plush vanilla bean sponge layers filled with whipped salted caramel buttercream and finished with an amber caramel drip.',
      isFeatured: true,
      isNewArrival: true,
      rating: 5.0,
      reviewCount: 31,
      servings: '2 Pound (8–10 servings)',
    ),
    // Custom Cakes
    const ProductModel(
      id: 'p-4',
      categoryId: 'cat-custom-cakes',
      categorySlug: 'custom-cakes',
      categoryName: 'Custom Cakes',
      name: 'Vintage Ruffle Custom Cake',
      slug: 'vintage-ruffle-custom-cake',
      sku: 'BB-CUS-01',
      price: 5500,
      stock: 10,
      imageUrl: 'assets/images/cat_custom_cakes.jpg',
      description:
          'Classic vintage-piped celebration cake customizable in butter yellow, blush pink, or ivory with your personalized message and flavor.',
      isFeatured: true,
      isNewArrival: true,
      rating: 5.0,
      reviewCount: 27,
      servings: '2 Pound (Customizable)',
    ),
    // Cookies
    const ProductModel(
      id: 'p-5',
      categoryId: 'cat-cookies',
      categorySlug: 'cookies',
      categoryName: 'Cookies',
      name: 'Molten Choco Chunk Cookies (6 pcs)',
      slug: 'molten-choco-chunk-cookies',
      sku: 'BB-COO-01',
      price: 1450,
      salePrice: 1290,
      stock: 25,
      imageUrl: 'assets/images/cat_cookies.jpg',
      description:
          'Thick, golden-brown bakery cookies loaded with dark and milk chocolate chunks — crisp edges with warm gooey centers.',
      isFeatured: true,
      isNewArrival: false,
      rating: 4.9,
      reviewCount: 64,
      servings: 'Box of 6',
    ),
    // Desserts
    const ProductModel(
      id: 'p-6',
      categoryId: 'cat-desserts',
      categorySlug: 'desserts',
      categoryName: 'Desserts',
      name: 'Lotus Biscoff & Berry Dessert Trio',
      slug: 'lotus-biscoff-dessert-trio',
      sku: 'BB-DES-01',
      price: 2100,
      stock: 14,
      imageUrl: 'assets/images/cat_desserts.jpg',
      description:
          'Three indulgent chilled dessert cups: Lotus Biscoff cheesecake, silky chocolate mousse, and fresh berry cream trifle.',
      isFeatured: true,
      isNewArrival: false,
      rating: 4.8,
      reviewCount: 19,
      servings: 'Pack of 3 Cups',
    ),
    const ProductModel(
      id: 'p-7',
      categoryId: 'cat-cupcakes',
      categorySlug: 'cupcakes',
      categoryName: 'Cupcakes',
      name: 'Double Chocolate Cherry Cupcakes',
      slug: 'double-chocolate-cherry-cupcakes',
      sku: 'BB-CUP-02',
      price: 1950,
      stock: 12,
      imageUrl: 'assets/images/cat_cupcakes.jpg',
      description:
          'Velvety cocoa sponge filled with dark fudge core and finished with whipped frosting and a cherry on top.',
      isFeatured: false,
      isNewArrival: false,
      rating: 4.9,
      reviewCount: 23,
      servings: 'Box of 6',
    ),
    const ProductModel(
      id: 'p-8',
      categoryId: 'cat-brownies',
      categorySlug: 'brownies',
      categoryName: 'Brownies',
      name: 'Triple Ganache Brownie Slab',
      slug: 'triple-ganache-brownie-slab',
      sku: 'BB-BRW-02',
      price: 2800,
      salePrice: 2450,
      stock: 8,
      imageUrl: 'assets/images/cat_brownies.jpg',
      description:
          'Shareable celebration brownie slab layered with milk, dark & butterscotch chocolate drizzle.',
      isFeatured: false,
      isNewArrival: false,
      rating: 5.0,
      reviewCount: 15,
      servings: '8–10 Squares',
    ),
  ];

  static final List<CustomerReviewModel> _reviews = [
    const CustomerReviewModel(
      id: 'r-1',
      customerName: 'Ayesha K.',
      initials: 'AK',
      city: 'Lahore',
      productName: 'Vintage Ruffle Custom Cake',
      productImageUrl: 'assets/images/cat_custom_cakes.jpg',
      title: 'Exactly like my inspiration pic!',
      quote:
          'The buttercream was so smooth and not overly sweet. Everyone at the birthday party kept asking where the cake was from.',
      rating: 5,
    ),
    const CustomerReviewModel(
      id: 'r-2',
      customerName: 'Hina M.',
      initials: 'HM',
      city: 'Islamabad',
      productName: 'Signature Fudge Brownie Box',
      productImageUrl: 'assets/images/cat_brownies.jpg',
      title: 'Most fudgy brownies ever',
      quote:
          'Crackly top, rich dark chocolate flavor, and arrived fresh and neatly packed. Already ordering another box for the weekend!',
      rating: 5,
    ),
    const CustomerReviewModel(
      id: 'r-3',
      customerName: 'Sara R.',
      initials: 'SR',
      city: 'Karachi',
      productName: 'Strawberry Swirl Cupcakes',
      productImageUrl: 'assets/images/cat_cupcakes.jpg',
      title: 'Softest sponge & prettiest swirl',
      quote:
          'Ordered for a bridal shower and they stole the show. You can truly taste the real butter quality in every bite.',
      rating: 5,
    ),
    const CustomerReviewModel(
      id: 'r-4',
      customerName: 'Zainab A.',
      initials: 'ZA',
      city: 'Rawalpindi',
      productName: 'Molten Choco Chunk Cookies',
      productImageUrl: 'assets/images/cat_cookies.jpg',
      title: 'Warm, chewy & addictive',
      quote:
          'Reheated them for 10 seconds and the chocolate pools were pure heaven. Fast WhatsApp response too!',
      rating: 5,
    ),
  ];

  static final List<RecentPurchaseModel> _recentPurchases = [
    const RecentPurchaseModel(
      firstName: 'Ayesha',
      city: 'Lahore',
      productName: 'Strawberry Swirl Cupcake Box',
      productSlug: 'strawberry-swirl-cupcakes',
      imageUrl: 'assets/images/cat_cupcakes.jpg',
    ),
    const RecentPurchaseModel(
      firstName: 'Fatima',
      city: 'Islamabad',
      productName: 'Signature Fudge Brownie Box',
      productSlug: 'signature-fudge-brownies',
      imageUrl: 'assets/images/cat_brownies.jpg',
    ),
    const RecentPurchaseModel(
      firstName: 'Mehwish',
      city: 'Lahore',
      productName: 'Vintage Ruffle Custom Cake',
      productSlug: 'vintage-ruffle-custom-cake',
      imageUrl: 'assets/images/cat_custom_cakes.jpg',
    ),
    const RecentPurchaseModel(
      firstName: '',
      city: '',
      productName: 'Molten Choco Chunk Cookies',
      productSlug: 'molten-choco-chunk-cookies',
      imageUrl: 'assets/images/cat_cookies.jpg',
      isFeatured: true,
    ),
  ];

  @override
  Future<AnnouncementModel> getAnnouncement() async => _announcement;

  @override
  Future<HeroSettingModel> getHeroSettings() async => _heroSetting;

  @override
  Future<List<CategoryModel>> getCategories() async {
    return List<CategoryModel>.unmodifiable(_categories);
  }

  @override
  Future<List<ProductModel>> getNewArrivals({int limit = 8}) async {
    return _products.where((p) => p.isNewArrival).take(limit).toList();
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts({int limit = 8}) async {
    return _products.where((p) => p.isFeatured).take(limit).toList();
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(
    String categorySlug, {
    String sort = 'newest',
  }) async {
    final list = _products.where((p) => p.categorySlug == categorySlug).toList();
    if (sort == 'price_asc') {
      list.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
    } else if (sort == 'price_desc') {
      list.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
    }
    return list;
  }

  @override
  Future<ProductModel?> getProductBySlug(String slug) async {
    for (final product in _products) {
      if (product.slug == slug) return product;
    }
    return null;
  }

  @override
  Future<List<ProductModel>> getRelatedProducts(
    ProductModel product, {
    int limit = 4,
  }) async {
    return _products
        .where((p) =>
            p.id != product.id &&
            p.categorySlug == product.categorySlug)
        .take(limit)
        .toList();
  }

  @override
  Future<List<ProductModel>> getProductsByOccasion(String occasionSlug) async =>
      _products.where((p) => p.occasions.contains(occasionSlug)).toList();

  @override
  Future<List<ProductModel>> getProductsByIds(List<String> ids) async =>
      _products.where((p) => ids.contains(p.id)).toList();

  final List<CorporateInquiryModel> _inquiries = [];

  @override
  Stream<List<OrderModel>> watchOrders({int limit = 50}) =>
      Stream.value(List<OrderModel>.unmodifiable(_orders.take(limit)));

  @override
  Future<void> submitCorporateInquiry(CorporateInquiryModel inquiry) async {
    _inquiries.insert(
      0,
      CorporateInquiryModel.fromMap(
        inquiry.toMap(),
        id: 'inq-${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
  }

  @override
  Future<List<CorporateInquiryModel>> getCorporateInquiries() async =>
      List.unmodifiable(_inquiries);

  @override
  Future<void> updateCorporateInquiryStatus(String id, String status) async {
    final i = _inquiries.indexWhere((x) => x.id == id);
    if (i < 0) return;
    final m = _inquiries[i].toMap()..['status'] = status;
    _inquiries[i] = CorporateInquiryModel.fromMap(m, id: id);
  }

  @override
  Future<List<CustomerReviewModel>> getReviews() async {
    return List<CustomerReviewModel>.unmodifiable(_reviews);
  }

  @override
  Future<List<RecentPurchaseModel>> getRecentPurchases() async {
    return List<RecentPurchaseModel>.unmodifiable(_recentPurchases);
  }

  @override
  Future<OrderModel> placeOrder(OrderModel order) async {
    _orders.insert(0, order);
    return order;
  }

  @override
  Future<OrderModel?> getOrderByNumber(String orderNumber) async {
    for (final order in _orders) {
      if (order.orderNumber == orderNumber) return order;
    }
    return null;
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    return List<OrderModel>.unmodifiable(_orders);
  }

  @override
  Future<List<ProductModel>> getAllProducts() async {
    return List<ProductModel>.unmodifiable(_products);
  }

  @override
  Future<ProductModel> saveProduct(ProductModel product) async {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      _products[idx] = product;
    } else {
      _products.insert(0, product);
    }
    return product;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
  }

  @override
  Future<CategoryModel> saveCategory(CategoryModel category) async {
    final idx = _categories.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      _categories[idx] = category;
    } else {
      _categories.add(category);
    }
    return category;
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId);
  }

  @override
  Future<OrderModel> updateOrderStatus(
    String orderNumber, {
    String? status,
    String? paymentStatus,
  }) async {
    final idx = _orders.indexWhere((o) => o.orderNumber == orderNumber);
    if (idx < 0) throw StateError('Order $orderNumber not found');
    final o = _orders[idx];
    final updated = OrderModel(
      orderNumber: o.orderNumber,
      customerName: o.customerName,
      email: o.email,
      phone: o.phone,
      address: o.address,
      city: o.city,
      deliveryNote: o.deliveryNote,
      paymentMethod: o.paymentMethod,
      paymentStatus: paymentStatus ?? o.paymentStatus,
      status: status ?? o.status,
      purchasePopupConsent: o.purchasePopupConsent,
      items: o.items,
      subtotal: o.subtotal,
      deliveryFee: o.deliveryFee,
      total: o.total,
      createdAt: o.createdAt,
    );
    _orders[idx] = updated;
    return updated;
  }

  @override
  Future<AnnouncementModel> saveAnnouncement(
    AnnouncementModel announcement,
  ) async {
    _announcement = announcement;
    return _announcement;
  }

  @override
  Future<HeroSettingModel> saveHeroSettings(HeroSettingModel hero) async {
    _heroSetting = hero;
    return _heroSetting;
  }
}

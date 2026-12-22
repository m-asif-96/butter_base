/// One purchasable size/weight option of a product, e.g. "2 lb" at Rs. 4,500.
class ProductVariant {
  const ProductVariant({required this.label, required this.price, this.salePrice});

  final String label;
  final double price;
  final double? salePrice;

  bool get isOnSale => salePrice != null && salePrice! > 0 && salePrice! < price;
  double get effectivePrice => isOnSale ? salePrice! : price;

  factory ProductVariant.fromMap(Map<String, dynamic> map) => ProductVariant(
        label: map['label']?.toString() ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0,
        salePrice: (map['salePrice'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'label': label,
        'price': price,
        'salePrice': salePrice,
      };

  @override
  bool operator ==(Object other) =>
      other is ProductVariant && other.label == label && other.price == price;

  @override
  int get hashCode => Object.hash(label, price);
}

/// Bakery product DTO (matches Firestore `products` schema and shopify-custom).
class ProductModel {
  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.categorySlug,
    required this.categoryName,
    required this.name,
    required this.slug,
    required this.sku,
    required this.price,
    this.salePrice,
    required this.stock,
    required this.imageUrl,
    this.galleryUrls = const [],
    required this.description,
    this.isFeatured = false,
    this.isNewArrival = false,
    this.rating = 4.9,
    this.reviewCount = 0,
    this.servings = '',
    this.variants = const [],
    this.flavours = const [],
    this.allowsCakeMessage = false,
    this.occasions = const [],
    this.pairedProductIds = const [],
  });

  final String id;
  final String categoryId;
  final String categorySlug;
  final String categoryName;
  final String name;
  final String slug;
  final String sku;
  final double price;
  final double? salePrice;
  final int stock;
  final String imageUrl;
  final List<String> galleryUrls;
  final String description;
  final bool isFeatured;
  final bool isNewArrival;
  final double rating;
  final int reviewCount;
  final String servings;

  /// Size/weight options; when non-empty the customer must pick one.
  final List<ProductVariant> variants;

  /// Flavour choices (e.g. Chocolate, Vanilla, Eggless); optional pick.
  final List<String> flavours;

  /// Whether the customer can type a message to be written on the cake.
  final bool allowsCakeMessage;

  /// Occasion slugs this product suits (see AppConstants.occasions).
  final List<String> occasions;

  /// Admin-picked "Frequently bought together" product IDs.
  final List<String> pairedProductIds;

  bool get hasVariants => variants.isNotEmpty;
  bool get needsOptions => hasVariants || flavours.isNotEmpty;

  /// Lowest price shown on cards ("From Rs. X").
  double get fromPrice => hasVariants
      ? variants.map((v) => v.effectivePrice).reduce((a, b) => a < b ? a : b)
      : effectivePrice;

  bool get isOnSale => salePrice != null && salePrice! > 0 && salePrice! < price;
  double get effectivePrice => isOnSale ? salePrice! : price;
  bool get inStock => stock > 0;

  List<String> get allImages => [imageUrl, ...galleryUrls];

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ProductModel(
      id: id ?? (map['id']?.toString() ?? ''),
      categoryId: map['categoryId']?.toString() ?? '',
      categorySlug: map['categorySlug']?.toString() ?? '',
      categoryName: map['categoryName']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      slug: map['slug']?.toString() ?? '',
      sku: map['sku']?.toString() ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      salePrice: (map['salePrice'] as num?)?.toDouble(),
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      imageUrl: map['imageUrl']?.toString() ?? '',
      galleryUrls: (map['galleryUrls'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      description: map['description']?.toString() ?? '',
      isFeatured: map['isFeatured'] as bool? ?? false,
      isNewArrival: map['isNewArrival'] as bool? ?? false,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.9,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      servings: map['servings']?.toString() ?? '',
      variants: (map['variants'] as List<dynamic>? ?? [])
          .map((e) => ProductVariant.fromMap(Map<String, dynamic>.from(e as Map)))
          .where((v) => v.label.isNotEmpty && v.price > 0)
          .toList(),
      flavours: (map['flavours'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .where((f) => f.isNotEmpty)
          .toList(),
      allowsCakeMessage: map['allowsCakeMessage'] as bool? ?? false,
      occasions: (map['occasions'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      pairedProductIds: (map['pairedProductIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'categoryId': categoryId,
        'categorySlug': categorySlug,
        'categoryName': categoryName,
        'name': name,
        'slug': slug,
        'sku': sku,
        'price': price,
        'salePrice': salePrice,
        'stock': stock,
        'imageUrl': imageUrl,
        'galleryUrls': galleryUrls,
        'description': description,
        'isFeatured': isFeatured,
        'isNewArrival': isNewArrival,
        'rating': rating,
        'reviewCount': reviewCount,
        'servings': servings,
        'variants': variants.map((v) => v.toMap()).toList(),
        'flavours': flavours,
        'allowsCakeMessage': allowsCakeMessage,
        'occasions': occasions,
        'pairedProductIds': pairedProductIds,
      };
}

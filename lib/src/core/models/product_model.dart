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
      };
}

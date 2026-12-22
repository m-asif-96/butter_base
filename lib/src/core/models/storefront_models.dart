import 'product_model.dart';

/// Storefront announcement marquee, hero banner, customer review, and popup models.
class AnnouncementModel {
  const AnnouncementModel({
    required this.enabled,
    required this.message,
    this.durationSeconds = 32,
  });

  final bool enabled;
  final String message;
  final int durationSeconds;
}

class HeroSettingModel {
  const HeroSettingModel({
    required this.enabled,
    required this.posterUrl,
    this.videoUrl,
    this.eyebrow = '',
    this.title = '',
    this.subtitle = '',
    this.ctaLabel = 'Shop Fresh Treats',
    this.heightFactor = 0.72,
  });

  final bool enabled;
  final String posterUrl;
  final String? videoUrl;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final double heightFactor;
}

class CustomerReviewModel {
  const CustomerReviewModel({
    required this.id,
    required this.customerName,
    required this.initials,
    required this.city,
    required this.productName,
    required this.productImageUrl,
    required this.title,
    required this.quote,
    required this.rating,
  });

  final String id;
  final String customerName;
  final String initials;
  final String city;
  final String productName;
  final String productImageUrl;
  final String title;
  final String quote;
  final int rating;
}

class RecentPurchaseModel {
  const RecentPurchaseModel({
    required this.firstName,
    required this.city,
    required this.productName,
    required this.productSlug,
    required this.imageUrl,
    this.isFeatured = false,
  });

  final String firstName;
  final String city;
  final String productName;
  final String productSlug;
  final String imageUrl;
  final bool isFeatured;
}

class CartItemModel {
  const CartItemModel({
    required this.product,
    required this.quantity,
    this.customNote,
    this.variant,
    this.flavour,
    this.cakeMessage,
  });

  final ProductModel product;
  final int quantity;
  final String? customNote;
  final ProductVariant? variant;
  final String? flavour;
  final String? cakeMessage;

  double get unitPrice => variant?.effectivePrice ?? product.effectivePrice;
  double get subtotal => unitPrice * quantity;

  /// "2 lb • Chocolate" — empty when no options were chosen.
  String get optionsLabel =>
      [variant?.label, flavour].whereType<String>().where((s) => s.isNotEmpty).join(' • ');

  /// Two lines are the same cart line only if every choice matches.
  bool sameLine(CartItemModel o) =>
      o.product.id == product.id &&
      o.variant?.label == variant?.label &&
      o.flavour == flavour &&
      o.cakeMessage == cakeMessage &&
      o.customNote == customNote;

  CartItemModel copyWith({int? quantity, String? customNote}) {
    return CartItemModel(
      product: product,
      quantity: quantity ?? this.quantity,
      customNote: customNote ?? this.customNote,
      variant: variant,
      flavour: flavour,
      cakeMessage: cakeMessage,
    );
  }

  Map<String, dynamic> toMap() => {
        'product': product.toMap(),
        'quantity': quantity,
        'customNote': customNote,
        'variant': variant?.toMap(),
        'flavour': flavour,
        'cakeMessage': cakeMessage,
      };

  factory CartItemModel.fromMap(Map<String, dynamic> map) => CartItemModel(
        product: ProductModel.fromMap(Map<String, dynamic>.from(map['product'] as Map)),
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
        customNote: map['customNote'] as String?,
        variant: map['variant'] == null
            ? null
            : ProductVariant.fromMap(Map<String, dynamic>.from(map['variant'] as Map)),
        flavour: map['flavour'] as String?,
        cakeMessage: map['cakeMessage'] as String?,
      );
}

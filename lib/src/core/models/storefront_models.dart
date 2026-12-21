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
  });

  final ProductModel product;
  final int quantity;
  final String? customNote;

  double get subtotal => product.effectivePrice * quantity;

  CartItemModel copyWith({int? quantity, String? customNote}) {
    return CartItemModel(
      product: product,
      quantity: quantity ?? this.quantity,
      customNote: customNote ?? this.customNote,
    );
  }
}

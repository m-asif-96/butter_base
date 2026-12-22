/// App-wide brand constants, copy, contact info, and static bakery metadata.
class AppConstants {
  AppConstants._();

  // Brand Identity
  static const String brandName = 'Butter Base';
  static const String brandTagline = 'Cake and Bakery';
  static const String currencySymbol = 'Rs.';
  static const String instagramHandle = '@butter_base';
  static const String instagramUrl = 'https://www.instagram.com/butter_base/';

  // Contact & WhatsApp (from official Butter Base logo)
  static const String phoneDisplay = '0325-3962741';
  static const String phoneRaw = '03253962741';
  static const String whatsappDigits = '923253962741';
  static const String whatsappDefaultMessage =
      'Hi Butter Base! I would like to inquire about ordering fresh baked treats.';

  // JazzCash manual transfer (no merchant account): customer sends money to
  // this number and WhatsApps the receipt; admin then marks the order Paid.
  static const String jazzcashNumber = phoneDisplay;
  /// Name shown on the JazzCash account — fill in so customers can verify it.
  static const String jazzcashAccountTitle = 'Nitasha Areej';

  static String whatsappUrl([String? message]) {
    final text = Uri.encodeComponent(message ?? whatsappDefaultMessage);
    return 'https://wa.me/$whatsappDigits?text=$text';
  }

  // Firebase Configuration Guard (configured for butter-base-bakery)
  static const bool useFirebase = true;

  // Layout Breakpoints
  static const double mobileBreakpoint = 640;
  static const double tabletBreakpoint = 1024;
  static const double maxContentWidth = 1280;

  // Bakery Categories (matches storefront menu)
  static const List<String> categoryOrder = [
    'cupcakes',
    'brownies',
    'cakes',
    'custom-cakes',
    'cookies',
    'desserts',
  ];

  // Storefront Copy
  static const String defaultAnnouncement =
      'Freshly baked daily  •  Custom cakes require 48 hours notice  •  Cash on Delivery available  •  Order on WhatsApp 0325-3962741';
  static const String heroEyebrow = 'FRESHLY BAKED WITH REAL BUTTER';
  static const String heroTitle = 'Handcrafted Cakes\n& Sweet Moments';
  static const String heroSubtitle =
      'Cupcakes, fudgy brownies, celebration cakes, custom designs, chewy cookies & artisan desserts — baked fresh to order.';
  static const String footerStoryTitle = 'Baked fresh.\nMade with love.';
  static const String footerStoryBody =
      'Every swirl of buttercream and fudgy square is crafted from quality ingredients right in the Butter Base kitchen.';

  // Shop-by-occasion tags (slug -> label). Admin tags products with these slugs.
  static const List<({String slug, String label, String emoji})> occasions = [
    (slug: 'birthday', label: 'Birthday', emoji: '🎂'),
    (slug: 'anniversary', label: 'Anniversary', emoji: '💞'),
    (slug: 'eid', label: 'Eid', emoji: '🌙'),
    (slug: 'wedding', label: 'Wedding & Mehndi', emoji: '💍'),
    (slug: 'baby-shower', label: 'Baby Shower', emoji: '🍼'),
    (slug: 'corporate', label: 'Corporate', emoji: '💼'),
  ];

  static String occasionLabel(String slug) => occasions
      .firstWhere((o) => o.slug == slug,
          orElse: () => (slug: slug, label: slug, emoji: '✦'))
      .label;

  /// Category slug whose products are offered as checkout add-ons
  /// (candles, greeting cards, balloons…).
  static const String addOnsCategorySlug = 'add-ons';

  // Bot quick questions
  static const List<String> botQuickQuestions = [
    'How do I order a custom cake?',
    'What are your delivery charges?',
    'How early should I order?',
    'What payment methods do you accept?',
  ];
}

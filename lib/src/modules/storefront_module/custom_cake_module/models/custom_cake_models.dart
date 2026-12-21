import 'package:flutter/material.dart';

/// Pure configuration models & pricing catalog for Butter Base custom cakes.
class CakeWeightOption {
  const CakeWeightOption({
    required this.label,
    required this.servings,
    required this.basePrice,
  });

  final String label;
  final String servings;
  final double basePrice;
}

class CakeAddOnOption {
  const CakeAddOnOption({
    required this.id,
    required this.label,
    required this.price,
  });

  final String id;
  final String label;
  final double price;
}

class CakeColorOption {
  const CakeColorOption({required this.label, required this.color});

  final String label;
  final Color color;
}

class CakeCatalog {
  CakeCatalog._();

  static const List<CakeWeightOption> weights = [
    CakeWeightOption(
      label: '1 Pound',
      servings: '4–6 servings',
      basePrice: 2800,
    ),
    CakeWeightOption(
      label: '2 Pound',
      servings: '8–10 servings',
      basePrice: 4900,
    ),
    CakeWeightOption(
      label: '3 Pound',
      servings: '12–16 servings',
      basePrice: 7100,
    ),
    CakeWeightOption(
      label: '4 Pound (2-Tier)',
      servings: '18–22 servings',
      basePrice: 9800,
    ),
    CakeWeightOption(
      label: '6 Pound (2-Tier)',
      servings: '25–30 servings',
      basePrice: 14200,
    ),
  ];

  static const List<String> shapes = [
    'Round',
    'Heart',
    'Square',
    'Vintage Lambeth',
  ];

  static const List<String> sponges = [
    'Vanilla Bean',
    'Rich Chocolate Fudge',
    'Red Velvet',
    'Lotus Biscoff',
    'Lemon Blueberry',
    'Coffee Walnut',
    'Strawberry Cream',
  ];

  static const List<String> fillings = [
    'Belgian Chocolate Ganache',
    'Salted Caramel',
    'Cream Cheese',
    'Strawberry Compote',
    'Lotus Spread',
    'Nutella Crunch',
  ];

  static const List<String> frostings = [
    'Smooth Buttercream',
    'Vintage Ruffles',
    'Whipped Cream',
    'Semi-Naked Floral',
    'Chocolate Drip',
    'Fondant Finish (+Rs. 1,200)',
  ];

  static const List<CakeColorOption> colors = [
    CakeColorOption(label: 'Butter Yellow', color: Color(0xFFFDB813)),
    CakeColorOption(label: 'Strawberry Blush', color: Color(0xFFE86F68)),
    CakeColorOption(label: 'Ivory Classic', color: Color(0xFFFFF6E5)),
    CakeColorOption(label: 'Cocoa Gold', color: Color(0xFF7B4F35)),
    CakeColorOption(label: 'Pastel Lilac', color: Color(0xFFCBB2E5)),
    CakeColorOption(label: 'Sky Blue', color: Color(0xFFAAD4F5)),
    CakeColorOption(label: 'Custom Theme', color: Color(0xFFEECBA5)),
  ];

  static const List<CakeAddOnOption> addOns = [
    CakeAddOnOption(id: 'eggless', label: 'Eggless Sponge', price: 300),
    CakeAddOnOption(id: 'flowers', label: 'Fresh Flowers', price: 700),
    CakeAddOnOption(id: 'gold', label: 'Edible Gold Leaf', price: 500),
    CakeAddOnOption(id: 'topper', label: 'Acrylic Topper', price: 450),
    CakeAddOnOption(
      id: 'cupcakes',
      label: 'Matching Cupcakes (6 pcs)',
      price: 1500,
    ),
  ];

  static const List<String> timeSlots = [
    '12:00 PM – 3:00 PM',
    '3:00 PM – 6:00 PM',
    '6:00 PM – 9:00 PM',
  ];
}

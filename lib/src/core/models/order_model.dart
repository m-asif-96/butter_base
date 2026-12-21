/// Firestore-ready Order & OrderItem DTOs matching shopify-custom schema.
class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.nameSnapshot,
    required this.priceSnapshot,
    required this.quantity,
    required this.imageUrl,
    this.customNote,
  });

  final String productId;
  final String nameSnapshot;
  final double priceSnapshot;
  final int quantity;
  final String imageUrl;
  final String? customNote;

  double get subtotal => priceSnapshot * quantity;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'nameSnapshot': nameSnapshot,
        'priceSnapshot': priceSnapshot,
        'quantity': quantity,
        'imageUrl': imageUrl,
        'customNote': customNote,
        'subtotal': subtotal,
      };

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId']?.toString() ?? '',
      nameSnapshot: map['nameSnapshot']?.toString() ?? '',
      priceSnapshot: (map['priceSnapshot'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: map['imageUrl']?.toString() ?? '',
      customNote: map['customNote']?.toString(),
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.orderNumber,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    this.deliveryNote = '',
    required this.paymentMethod,
    this.paymentStatus = 'unpaid',
    this.status = 'pending',
    this.purchasePopupConsent = false,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.createdAt,
  });

  final String orderNumber;
  final String customerName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String deliveryNote;
  final String paymentMethod; // 'cod' | 'bank' | 'card'
  final String paymentStatus; // 'unpaid' | 'paid'
  final String status; // 'pending' | 'confirmed' | 'baking' | 'delivered' | 'cancelled'
  final bool purchasePopupConsent;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final DateTime createdAt;

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'bank':
        return 'Bank Transfer / Easypaisa / JazzCash';
      case 'card':
        return 'Card Payment';
      default:
        return 'Cash on Delivery';
    }
  }

  Map<String, dynamic> toMap() => {
        'orderNumber': orderNumber,
        'customerName': customerName,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'deliveryNote': deliveryNote,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'status': status,
        'purchasePopupConsent': purchasePopupConsent,
        'items': items.map((i) => i.toMap()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'createdAt': createdAt.toIso8601String(),
      };

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderNumber: map['orderNumber']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      deliveryNote: map['deliveryNote']?.toString() ?? '',
      paymentMethod: map['paymentMethod']?.toString() ?? 'cod',
      paymentStatus: map['paymentStatus']?.toString() ?? 'unpaid',
      status: map['status']?.toString() ?? 'pending',
      purchasePopupConsent: map['purchasePopupConsent'] as bool? ?? false,
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0,
      total: (map['total'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

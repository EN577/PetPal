import 'package:petpal_app/data/models/order_item_model.dart';

class Order {
  final String id;
  final DateTime createdAt;
  final double totalPrice;
  final String deliveryAddress;
  final String deliveryCountry;
  final String deliveryPostalCode;
  final String deliveryStatus;
  final String paymentType;
  final List<OrderItem> items;

  Order({
    required this.id, required this.createdAt, required this.totalPrice,
    required this.deliveryAddress, required this.deliveryCountry,
    required this.deliveryPostalCode, required this.deliveryStatus,
    required this.paymentType, required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'].toString(),
    createdAt: json['createdAt'] != null
        ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
        : DateTime.now(),
    totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
    deliveryAddress: json['deliveryAddress'] as String? ?? '',
    deliveryCountry: json['deliveryCountry'] as String? ?? '',
    deliveryPostalCode: json['deliveryPostalCode'] as String? ?? '',
    deliveryStatus: json['deliveryStatus'] as String? ?? '',
    paymentType: json['paymentType'] as String? ?? '',
    items: (json['items'] as List<dynamic>? ?? [])
        .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  String get statusLabel {
    switch (deliveryStatus.toUpperCase()) {
      case 'PENDING':    return 'Pendiente';
      case 'PROCESSING': return 'En proceso';
      case 'SHIPPED':    return 'En camino';
      case 'DELIVERED':  return 'Entregado';
      case 'CANCELLED':  return 'Cancelado';
      default:           return deliveryStatus;
    }
  }

  String get firstProductName => items.isNotEmpty ? items.first.productName : '';
  int get totalQuantity => items.fold(0, (s, i) => s + i.quantity);
}

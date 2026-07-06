class CartItem {
  final String itemId;
  final String productId;
  final String productName;
  final double unitPrice;
  int quantity;
  final double subtotal;

  CartItem({
    required this.itemId, required this.productId, required this.productName,
    required this.unitPrice, required this.quantity, required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    itemId: json['itemId'].toString(),
    productId: json['productId'].toString(),
    productName: json['productName'] as String? ?? '',
    unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
  );
  double get calculatedSubtotal => unitPrice * quantity;
}
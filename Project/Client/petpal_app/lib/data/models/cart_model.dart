import 'package:petpal_app/data/models/cart_item_model.dart';

class Cart {
  final String cartId;
  final List<CartItem> items;
  final double total;

  Cart({required this.cartId, required this.items, required this.total});

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
    cartId: json['cartId'].toString(),
    items: (json['items'] as List<dynamic>? ?? [])
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    total: (json['total'] as num?)?.toDouble() ?? 0,
  );

  double get calculatedTotal => items.fold(0, (s, i) => s + i.calculatedSubtotal);
  bool get isEmpty => items.isEmpty;
  int get length => items.length;
}


import 'package:petpal_app/core/network/api_client.dart';
import 'package:petpal_app/data/models/cart_model.dart';
import 'package:petpal_app/data/models/order_model.dart';
import 'package:petpal_app/data/models/payment_method_model.dart';
import 'package:petpal_app/data/models/product_category_model.dart';
import 'package:petpal_app/data/models/product_model.dart';
import 'package:petpal_app/data/models/product_review_model.dart';


class PetMarktRemoteDataSource {
  final _client = ApiClient();

  Future<List<ProductCategory>> getCategories() async {
    final res = await _client.get('/product-categories?size=50');
    return ApiClient.parseList(
      res,
    ).map((e) => ProductCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> searchProducts({
    String? keyword,
    String? categoryId,
  }) async {
    var path = '/products?size=50';
    if (keyword != null && keyword.isNotEmpty) {
      path += '&keyword=${Uri.encodeComponent(keyword)}';
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      path += '&categoryId=$categoryId';
    }
    return ApiClient.parseList(
      await _client.get(path),
    ).map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> getProduct(String id) async => Product.fromJson(
    ApiClient.parseResponse(await _client.get('/products/$id')),
  );

  Future<List<Review>> getReviews(String productId) async =>
      ApiClient.parseList(
        await _client.get('/products/$productId/reviews?size=50'),
      ).map((e) => Review.fromJson(e as Map<String, dynamic>)).toList();

  Future<Review> createReview({
    required String productId,
    required String title,
    required String text,
    required int rating,
  }) async {
    final res = await _client.post('/products/reviews', {
      'productId': int.parse(productId),
      'reviewTitle': title,
      'reviewText': text,
      'rating': rating,
    });
    return Review.fromJson(ApiClient.parseResponse(res));
  }

  Future<void> deleteReview(String reviewId) async {
    final res = await _client.delete('/products/reviews/$reviewId');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<Product> createProduct(Product p) async => Product.fromJson(
    ApiClient.parseResponse(
      await _client.post('/products', p.toJson(categoryId: p.categoryId)),
    ),
  );

  Future<Product> updateProduct(String id, Product p) async => Product.fromJson(
    ApiClient.parseResponse(
      await _client.put('/products/$id', p.toJson(categoryId: p.categoryId)),
    ),
  );

  Future<void> deleteProduct(String id) async {
    final res = await _client.delete('/products/$id');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<Cart> getCart() async =>
      Cart.fromJson(ApiClient.parseResponse(await _client.get('/cart')));

  Future<Cart> addToCart(String productId, int quantity) async => Cart.fromJson(
    ApiClient.parseResponse(
      await _client.post('/cart/items', {
        'productId': int.parse(productId),
        'quantity': quantity,
      }),
    ),
  );

  Future<Cart> updateCartItem(String itemId, int quantity) async =>
      Cart.fromJson(
        ApiClient.parseResponse(
          await _client.put('/cart/items/$itemId', {'quantity': quantity}),
        ),
      );

  Future<Cart> removeFromCart(String itemId) async => Cart.fromJson(
    ApiClient.parseResponse(await _client.delete('/cart/items/$itemId')),
  );

  Future<void> clearCart() async {
    final res = await _client.delete('/cart');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<List<Map<String, dynamic>>> getWishlist() async {
    final data = ApiClient.parseResponse(await _client.get('/wishlist'));
    return (data['items'] as List<dynamic>? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }

  Future<String> addToWishlist(String productId) async {
    final data = ApiClient.parseResponse(
      await _client.post('/wishlist/items', {
        'productId': int.parse(productId),
      }),
    );
    final items = (data['items'] as List<dynamic>? ?? []);
    final match = items.cast<Map<String, dynamic>>().lastWhere(
      (i) => i['productId'].toString() == productId,
      orElse: () => <String, dynamic>{},
    );
    return match['itemId']?.toString() ?? '';
  }

  Future<void> removeFromWishlist(String itemId) async {
    await _client.delete('/wishlist/items/$itemId');
  }

  Future<Order> createOrder({
    required String address,
    required String country,
    required String postalCode,
    Map<String, dynamic>? paymentInfo,
  }) async {
    final body = <String, dynamic>{
      'address': address,
      'country': country,
      'postalCode': postalCode,
    };
    if (paymentInfo != null) body['paymentInfo'] = paymentInfo;
    return Order.fromJson(
      ApiClient.parseResponse(await _client.post('/orders', body)),
    );
  }

  Future<List<Order>> getOrders() async => ApiClient.parseList(
    await _client.get('/orders?size=50'),
  ).map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<PaymentMethod>> getPaymentMethods() async => ApiClient.parseList(
    await _client.get('/payment-methods/own'),
  ).map((e) => PaymentMethod.fromJson(e as Map<String, dynamic>)).toList();

  Future<void> deletePaymentMethod(String id) async {
    final res = await _client.delete('/payment-methods/$id');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<void> deleteAllPaymentMethods() async {
    final res = await _client.delete('/payment-methods/own');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }
}

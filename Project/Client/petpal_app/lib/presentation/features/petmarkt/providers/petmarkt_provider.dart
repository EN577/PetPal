import 'package:flutter/material.dart';
import 'package:petpal_app/data/datasource/sources/petmarkt_remote.dart';
import 'package:petpal_app/data/models/cart_item_model.dart';
import 'package:petpal_app/data/models/cart_model.dart';
import 'package:petpal_app/data/models/order_model.dart';
import 'package:petpal_app/data/models/payment_method_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/data/models/product_category_model.dart';
import 'package:petpal_app/data/models/product_model.dart';
import 'package:petpal_app/data/models/product_review_model.dart';
import 'package:petpal_app/presentation/features/account/providers/pets_provider.dart';


class PetMarktProvider extends ChangeNotifier {
  final PetMarktRemoteDataSource _remote;
  final PetsProvider _petsProvider;

  PetMarktProvider({
    required PetMarktRemoteDataSource remote,
    required PetsProvider petsProvider,
  }) : _remote = remote,
       _petsProvider = petsProvider;

  List<Product> _products = [];
  List<ProductCategory> _categories = [];
  Cart? _cart;
  List<Order> _orders = [];
  List<PaymentMethod> _paymentMethods = [];
  Map<String, List<Review>?> _reviews = {};

  bool _isLoading = false;
  bool _cartLoading = false;
  String? _error;

  String _searchQuery = '';
  String _selectedCategoryId = '';
  double _maxPrice = 200;
  String? _selectedPetId;

  bool get isLoading => _isLoading;
  bool get cartLoading => _cartLoading;
  String? get error => _error;
  List<Product> get products => _products;
  List<ProductCategory> get categories => _categories;
  Cart? get cartObj => _cart;
  List<CartItem> get cart => _cart?.items ?? [];
  List<Order> get orders => _orders;
  List<PaymentMethod> get paymentMethods => _paymentMethods;
  String get searchQuery => _searchQuery;
  String get selectedCategoryId => _selectedCategoryId;
  double get maxPrice => _maxPrice;
  String? get selectedPetId => _selectedPetId;
  List<PetModel> get userPets => _petsProvider.pets;

  bool get hasActiveFilter =>
      _selectedCategoryId.isNotEmpty ||
      _selectedPetId != null ||
      _maxPrice < _safeMaxPrice;

  int get cartItemCount => cart.fold(0, (s, i) => s + i.quantity);
  double get cartTotal => _cart?.calculatedTotal ?? 0;

  static const double _kMaxPriceCap = 200.0;
  double get _safeMaxPrice {
    if (_products.isEmpty) return _kMaxPriceCap;
    final max = _products.map((p) => p.price).reduce((a, b) => a > b ? a : b);
    return max > _kMaxPriceCap ? max : _kMaxPriceCap;
  }

  List<String> get categoryNames {
    final names = _categories.map((c) => c.name).toList()..sort();
    return ['Todos', ...names];
  }

  String get selectedCategory {
    if (_selectedCategoryId.isEmpty) return 'Todos';
    return _categories
            .cast<ProductCategory?>()
            .firstWhere((c) => c?.id == _selectedCategoryId, orElse: () => null)
            ?.name ??
        'Todos';
  }

  void setCategory(String name) {
    _selectedCategoryId = name == 'Todos'
        ? ''
        : (_categories
                  .cast<ProductCategory?>()
                  .firstWhere((c) => c?.name == name, orElse: () => null)
                  ?.id ??
              '');
    notifyListeners();
  }

  String get selectedAnimalType => 'Todos';
  double get minRating => 0;
  List<String> get animalTypes => ['Todos'];
  void setAnimalType(String _) {}
  void setMinRating(double _) {}

  List<Product> get filteredProducts => _products.where((p) {
    final matchSearch =
        _searchQuery.isEmpty ||
        p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        p.categoryName.toLowerCase().contains(_searchQuery.toLowerCase());
    final matchCat =
        _selectedCategoryId.isEmpty || p.categoryId == _selectedCategoryId;
    final matchPrice = p.price <= _maxPrice;
    bool matchPet = true;
    if (_selectedPetId != null) {
      final pet = _petsProvider.pets.cast<PetModel?>().firstWhere(
        (p) => p?.id == _selectedPetId,
        orElse: () => null,
      );
      if (pet?.animalTypeName != null) {
        final petType = pet!.animalTypeName!.toLowerCase();
        matchPet =
            p.categoryName.toLowerCase().contains(petType) ||
            p.name.toLowerCase().contains(petType);
      }
    }
    return matchSearch && matchCat && matchPrice && matchPet;
  }).toList();

  List<Product> get wishlist => _products.where((p) => p.isWishlisted).toList();
  List<Review>? reviewsFor(String productId) => _reviews[productId];

  bool hasBoughtProduct(String productId) => _orders.any(
    (o) =>
        o.items.any((i) => i.productId == productId) &&
        o.deliveryStatus.toUpperCase() == 'DELIVERED',
  );

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _remote.getCategories(),
        _remote.searchProducts(),
        _remote.getCart(),
        _remote.getOrders(),
        _remote.getPaymentMethods(),
        _remote.getWishlist(),
      ]);
      _categories = results[0] as List<ProductCategory>;
      _products = results[1] as List<Product>;
      _cart = results[2] as Cart;
      _orders = results[3] as List<Order>;
      _paymentMethods = results[4] as List<PaymentMethod>;
      _syncWishlistFlags(results[5] as List<Map<String, dynamic>>);
      _maxPrice = _safeMaxPrice;
      _reviews = {};
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadProductsIfNeeded() async {
    if (_products.isNotEmpty) return;
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _remote.getCategories(),
        _remote.searchProducts(),
      ]);
      _categories = results[0] as List<ProductCategory>;
      _products = results[1] as List<Product>;
      _maxPrice = _safeMaxPrice;
      _reviews = {};
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _syncWishlistFlags(List<Map<String, dynamic>> items) {
    final map = {
      for (final i in items) i['productId'].toString(): i['itemId'].toString(),
    };
    for (final p in _products) {
      p.isWishlisted = map.containsKey(p.id);
      p.wishlistItemId = map[p.id];
    }
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setPetFilter(String? petId) {
    _selectedPetId = petId;
    notifyListeners();
  }

  void setMaxPrice(double v) {
    _maxPrice = v;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategoryId = '';
    _selectedPetId = null;
    _maxPrice = _safeMaxPrice;
    notifyListeners();
  }

  Future<bool> addToCart(Product product, {int quantity = 1}) async {
    if (!product.inStock) return false;
    _cartLoading = true;
    notifyListeners();
    try {
      _cart = await _remote.addToCart(product.id, quantity);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _cartLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateQuantity(String itemId, int quantity) async {
    try {
      _cart = quantity <= 0
          ? await _remote.removeFromCart(itemId)
          : await _remote.updateCartItem(itemId, quantity);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeFromCart(String itemId) async {
    try {
      _cart = await _remote.removeFromCart(itemId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> clearCart() async {
    try {
      await _remote.clearCart();
      _cart = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleWishlist(Product product) async {
    if (product.isWishlisted && product.wishlistItemId != null) {
      try {
        await _remote.removeFromWishlist(product.wishlistItemId!);
        product.isWishlisted = false;
        product.wishlistItemId = null;
        notifyListeners();
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    } else {
      try {
        final itemId = await _remote.addToWishlist(product.id);
        product.isWishlisted = true;
        product.wishlistItemId = itemId;
        notifyListeners();
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    }
  }

  Future<void> loadReviews(String productId) async {
    _reviews[productId] = null;
    notifyListeners();
    try {
      final reviews = await _remote.getReviews(productId);
      _reviews[productId] = reviews;
    } catch (_) {
      _reviews[productId] = [];
    }
    notifyListeners();
  }

  Future<bool> addReview(
    String productId, {
    required String title,
    required String text,
    required int rating,
  }) async {
    try {
      final r = await _remote.createReview(
        productId: productId,
        title: title,
        text: text,
        rating: rating,
      );
      if (_reviews[productId] != null) {
        _reviews[productId] = [r, ..._reviews[productId]!];
      } else {
        _reviews[productId] = [r];
      }
      final idx = _products.indexWhere((p) => p.id == productId);
      if (idx >= 0) {
        final p = _products[idx];
        final newCount = p.reviewCount + 1;
        final newAvg = ((p.averageRating * p.reviewCount) + rating) / newCount;
        _products[idx] = Product(
          id: p.id,
          name: p.name,
          description: p.description,
          price: p.price,
          stock: p.stock,
          image: p.image,
          categoryId: p.categoryId,
          categoryName: p.categoryName,
          averageRating: newAvg,
          reviewCount: newCount,
          isWishlisted: p.isWishlisted,
          wishlistItemId: p.wishlistItemId,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReview(String reviewId, String productId) async {
    try {
      await _remote.deleteReview(reviewId);
      final list = _reviews[productId];
      if (list != null) {
        _reviews[productId] = list.where((r) => r.id != reviewId).toList();
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> placeOrder({
    required String address,
    required String country,
    required String postalCode,
    required Map<String, dynamic> paymentInfo,
  }) async {
    try {
      final order = await _remote.createOrder(
        address: address,
        country: country,
        postalCode: postalCode,
        paymentInfo: paymentInfo,
      );
      _orders.insert(0, order);
      _cart = null;
      if (paymentInfo['saveMethod'] == true) {
        _paymentMethods = await _remote.getPaymentMethods();
      }
      final freshProducts = await _remote.searchProducts();
      _mergeProducts(freshProducts);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _mergeProducts(List<Product> fresh) {
    final oldMap = {for (final p in _products) p.id: p};
    _products = fresh.map((p) {
      final old = oldMap[p.id];
      if (old != null) {
        p.isWishlisted = old.isWishlisted;
        p.wishlistItemId = old.wishlistItemId;
      }
      return p;
    }).toList();
  }

  Future<void> refreshPaymentMethods() async {
    try {
      _paymentMethods = await _remote.getPaymentMethods();
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> deletePaymentMethod(String id) async {
    try {
      await _remote.deletePaymentMethod(id);
      _paymentMethods.removeWhere((m) => m.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAllPaymentMethods() async {
    try {
      await _remote.deleteAllPaymentMethods();
      _paymentMethods.clear();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createProduct(Product p) async {
    try {
      final created = await _remote.createProduct(p);
      _products.add(created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProductById(String id, Product p) async {
    try {
      final updated = await _remote.updateProduct(id, p);
      final idx = _products.indexWhere((x) => x.id == id);
      if (idx >= 0) _products[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _remote.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void addProduct(Product p) => createProduct(p);
  void updateProduct(Product p) => updateProductById(p.id, p);
  void confirmOrder() {}
  void cancelOrder(String _) {}
}

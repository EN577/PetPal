class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String? image;
  final String categoryId;
  final String categoryName;
  final double averageRating;
  final int reviewCount;
  bool isWishlisted;
  String? wishlistItemId;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.image,
    required this.categoryId,
    required this.categoryName,
    this.averageRating = 0,
    this.reviewCount = 0,
    this.isWishlisted = false,
    this.wishlistItemId,
  });

  String get category => categoryName;
  double get rating => averageRating;
  bool get inStock => stock > 0;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'].toString(),
    name: json['productName'] as String? ?? '',
    description: json['description'] as String? ?? '',
    price: (json['unitPrice'] as num?)?.toDouble() ?? 0,
    stock: (json['stock'] as num?)?.toInt() ?? 0,
    image: json['image'] as String?,
    categoryId: json['categoryId']?.toString() ?? '',
    categoryName: json['categoryName'] as String? ?? '',
    averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
    reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson({required String categoryId}) => {
    'productName': name,
    'description': description,
    'unitPrice': price,
    'stock': stock,
    'categoryId': int.tryParse(categoryId) ?? int.tryParse(this.categoryId) ?? 0,
    if (image != null && image!.isNotEmpty) 'image': image,
  };
}

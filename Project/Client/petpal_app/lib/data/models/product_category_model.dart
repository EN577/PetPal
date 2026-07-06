class ProductCategory {
  final String id;
  final String name;
  ProductCategory({required this.id, required this.name});
  factory ProductCategory.fromJson(Map<String, dynamic> json) => ProductCategory(
    id: json['id'].toString(), name: json['name'] as String? ?? '');
}
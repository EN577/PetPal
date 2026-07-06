class Hospital {
  final String id;
  final String name;
  final String? image;
  final String address;
  final String city;
  final String phone;
  final String email;
  final double rating;
  bool isFavorite;

  Hospital({
    required this.id,
    required this.name,
    this.image,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.rating,
    this.isFavorite = false,
  });
}

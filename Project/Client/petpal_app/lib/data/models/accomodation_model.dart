class Accommodation {
  final String id;
  final String name;
  final String address;
  final String city;
  final String description;
  final double rating;
  final String? image;
  final String phone;
  final String email;
  bool isFavorite;

  Accommodation({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.description,
    required this.rating,
    this.image,
    required this.phone,
    required this.email,
    this.isFavorite = false,
  });
}

enum PetTopiaType { accommodation, caretaker }

class VetClinic {
  final String id;
  final String clinicName;
  final String address;
  final String city;
  final String phoneNumber;
  final String email;
  final String? coverImage;
  final double? latitude;
  final double? longitude;
  bool isFavorite;
  String? favoriteId;

  VetClinic({
    required this.id,
    required this.clinicName,
    required this.address,
    required this.city,
    required this.phoneNumber,
    required this.email,
    this.coverImage,
    this.latitude,
    this.longitude,
    this.isFavorite = false,
    this.favoriteId,
  });

  factory VetClinic.fromJson(Map<String, dynamic> json) => VetClinic(
        id: json['id'].toString(),
        clinicName: json['clinicName'] as String? ?? '',
        address: json['address'] as String? ?? '',
        city: json['city'] as String? ?? '',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        email: json['email'] as String? ?? '',
        coverImage: json['coverImage'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'clinicName': clinicName,
        'address': address,
        'city': city,
        'phoneNumber': phoneNumber,
        'email': email,
        if (coverImage != null && coverImage!.isNotEmpty) 'coverImage': coverImage,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}
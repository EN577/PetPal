class FavoriteClinic {
  final String id;
  final String clinicId;
  final String clinicName;
  final String city;
  final String? coverImage;

  FavoriteClinic({
    required this.id,
    required this.clinicId,
    required this.clinicName,
    required this.city,
    this.coverImage,
  });

  factory FavoriteClinic.fromJson(Map<String, dynamic> json) => FavoriteClinic(
        id: json['id'].toString(),
        clinicId: json['clinicId'].toString(),
        clinicName: json['clinicName'] as String? ?? '',
        city: json['city'] as String? ?? '',
        coverImage: json['coverImage'] as String?,
      );
}

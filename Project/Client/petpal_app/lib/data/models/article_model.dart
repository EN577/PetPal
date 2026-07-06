class Article {
  final String id;
  final String title;
  final String subtitle;
  final String content;
  final String? image;
  final DateTime? createdAt;
  final String? animalTypeId;
  final String animalType;

  Article({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.content,
    this.image,
    this.createdAt,
    this.animalTypeId,
    this.animalType = '',
  });

  factory Article.fromSummaryJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      content: '',
      image: json['coverImage'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      animalTypeId: json['animalTypeId']?.toString(),
    );
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      content: json['content'] as String? ?? '',
      image: json['coverImage'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      animalTypeId: json['animalTypeId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'content': content,
        if (image != null && image!.isNotEmpty) 'coverImage': image,
        if (animalTypeId != null) 'animalTypeId': int.tryParse(animalTypeId!),
      };
}

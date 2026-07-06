class Review {
  final String id;
  final String reviewTitle;
  final String reviewText;
  final int rating;
  final DateTime createdAt;
  final String userFullName;

  Review({
    required this.id, required this.reviewTitle, required this.reviewText,
    required this.rating, required this.createdAt, required this.userFullName,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'].toString(),
    reviewTitle: json['reviewTitle'] as String? ?? '',
    reviewText: json['reviewText'] as String? ?? '',
    rating: (json['rating'] as num?)?.toInt() ?? 0,
    createdAt: json['createdAt'] != null
        ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
        : DateTime.now(),
    userFullName: json['userFullName'] as String? ?? '',
  );
}
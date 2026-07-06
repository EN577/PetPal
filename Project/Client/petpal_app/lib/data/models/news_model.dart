class News {
  final String title;
  final String description;
  final String content;
  final String? imageUrl;
  final String? imageAsset;
  final String? publishedAt;
  final String? sourceName;
  final String? articleUrl;

  News({
    required this.title,
    required this.description,
    required this.content,
    this.imageUrl,
    this.imageAsset,
    this.publishedAt,
    this.sourceName,
    this.articleUrl,
  });

  String get image => imageAsset ?? '';
  bool get hasNetworkImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get hasAssetImage => imageAsset != null && imageAsset!.isNotEmpty;

  String get cleanContent {
    if (content.isEmpty) return '';

    String cleaned = content
        .replaceAll(RegExp(r'\s*\[\s*\+?\d+\s*chars?\]', caseSensitive: false),'').trim();

    if (cleaned.endsWith('...')) {
      cleaned = cleaned.substring(0, cleaned.length - 3).trim();
    } else if (cleaned.endsWith('..')) {
      cleaned = cleaned.substring(0, cleaned.length - 2).trim();
    }
    if (cleaned.isEmpty) return '';
    const int maxChars = 600;
    if (cleaned.length > maxChars) {
      final candidate = cleaned.substring(0, maxChars);
      final lastSpace = candidate.lastIndexOf(' ');
      cleaned = lastSpace > 0 ? candidate.substring(0, lastSpace) : candidate;
    } else {
      final lastSpace = cleaned.lastIndexOf(' ');
      if (lastSpace > 0 && cleaned.length - lastSpace < 12) {
        cleaned = cleaned.substring(0, lastSpace);
      }
    }
    cleaned = cleaned.replaceAll(RegExp(r'[\s,.:;!?\-–—]+$'), '');
    return '$cleaned...';
  }

  factory News.fromGNewsJson(Map<String, dynamic> json) {
    final source = json['source'] as Map<String, dynamic>?;
    return News(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      content: json['content'] as String? ?? '',
      imageUrl: json['image'] as String?,
      publishedAt: json['publishedAt'] as String?,
      sourceName: source?['name'] as String?,
      articleUrl: json['url'] as String?,
    );
  }
}

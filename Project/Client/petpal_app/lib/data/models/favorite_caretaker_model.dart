class FavoriteCaretaker {
  final String id;
  final String caretakerId;
  final String caretakerFullName;
  final String caretakerTitle;
  final String typeName;

  FavoriteCaretaker({
    required this.id,
    required this.caretakerId,
    required this.caretakerFullName,
    required this.caretakerTitle,
    required this.typeName,
  });

  factory FavoriteCaretaker.fromJson(Map<String, dynamic> json) =>
      FavoriteCaretaker(
        id: json['id'].toString(),
        caretakerId: json['caretakerId'].toString(),
        caretakerFullName: json['caretakerFullName'] as String? ?? '',
        caretakerTitle: json['caretakerTitle'] as String? ?? '',
        typeName: json['typeName'] as String? ?? '',
      );
}
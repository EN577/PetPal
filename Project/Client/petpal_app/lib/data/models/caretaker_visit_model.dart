class CaretakerVisit {
  final String id;
  final String caretakerId;
  final String caretakerFullName;
  final String caretakerTitle;
  final String petId;
  final String petName;
  final String userId;
  final DateTime startDate;
  final DateTime endDate;
  final String status;

  CaretakerVisit({
    required this.id,
    required this.caretakerId,
    required this.caretakerFullName,
    required this.caretakerTitle,
    required this.petId,
    required this.petName,
    required this.userId,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  bool get isUpcoming => endDate.isAfter(DateTime.now());

  factory CaretakerVisit.fromJson(Map<String, dynamic> json) => CaretakerVisit(
        id: json['id'].toString(),
        caretakerId: json['caretakerId'].toString(),
        caretakerFullName: json['caretakerFullName'] as String? ?? '',
        caretakerTitle: json['caretakerTitle'] as String? ?? '',
        petId: json['petId'].toString(),
        petName: json['petName'] as String? ?? '',
        userId: json['userId'].toString(),
        startDate: DateTime.parse(json['startDate'].toString()),
        endDate: DateTime.parse(json['endDate'].toString()),
        status: json['status'] as String? ?? '',
      );
}
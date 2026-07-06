class DoctorVisit {
  final String id;
  final String doctorId;
  final String doctorFullName;
  final String clinicId;
  final String clinicName;
  final String petId;
  final String petName;
  final String userId;
  final DateTime visitDatetime;
  final String status;
  final String observation;
  final String? petCoverImage;

  DoctorVisit({
    required this.id,
    required this.doctorId,
    required this.doctorFullName,
    required this.clinicId,
    required this.clinicName,
    required this.petId,
    required this.petName,
    required this.userId,
    required this.visitDatetime,
    required this.status,
    required this.observation,
    this.petCoverImage,
  });

  bool get isUpcoming => visitDatetime.isAfter(DateTime.now());

  factory DoctorVisit.fromJson(Map<String, dynamic> json) => DoctorVisit(
        id: json['id'].toString(),
        doctorId: json['doctorId'].toString(),
        doctorFullName: json['doctorFullName'] as String? ?? '',
        clinicId: json['clinicId'].toString(),
        clinicName: json['clinicName'] as String? ?? '',
        petId: json['petId'].toString(),
        petName: json['petName'] as String? ?? '',
        userId: json['userId'].toString(),
        visitDatetime: DateTime.parse(json['visitDatetime'].toString()),
        status: json['status'] as String? ?? '',
        observation: json['observation'] as String? ?? '',
        petCoverImage: json['petCoverImage'] as String?,
      );
}
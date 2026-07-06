class Doctor {
  final String id;
  final String firstName;
  final String lastName;
  final String clinicId;

  Doctor({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.clinicId,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
        id: json['id'].toString(),
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        clinicId: json['clinicId'].toString(),
      );
}
class PetModel {
  final String id;
  final String name;
  final String? image;
  final DateTime? dateOfBirth;
  final String? breedId;
  final String? ownerId;
  final String? breedName;
  final String? animalTypeName;

  PetModel({
    required this.id,
    required this.name,
    this.image,
    this.dateOfBirth,
    this.breedId,
    this.ownerId,
    this.breedName,
    this.animalTypeName,
  });

  factory PetModel.fromJson(Map<String, dynamic> json) {
    return PetModel(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      image: json['image'] as String?,
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'].toString())
          : null,
      breedId: json['breedId']?.toString(),
      ownerId: json['ownerId']?.toString(),
      breedName: json['breedName'] as String?,
      animalTypeName: json['animalTypeName'] as String?,
    );
  }

  Map<String, dynamic> toCreateJson() {
    final map = <String, dynamic>{'name': name};
    if (breedId != null && breedId!.isNotEmpty) {
      map['breedId'] = int.tryParse(breedId!);
    }
    if (dateOfBirth != null) {
      map['dateOfBirth'] =
          '${dateOfBirth!.year}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}';
    }
    if (image != null && image!.isNotEmpty) {
      map['image'] = image;
    }
    return map;
  }

  int? get ageInYears {
    if (dateOfBirth == null) return null;
    final today = DateTime.now();
    int age = today.year - dateOfBirth!.year;
    if (today.month < dateOfBirth!.month ||
        (today.month == dateOfBirth!.month &&
            today.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }
}

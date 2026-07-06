class AnimalKingdom {
  final String id;
  final String kingdomName;

  AnimalKingdom({required this.id, required this.kingdomName});

  factory AnimalKingdom.fromJson(Map<String, dynamic> json) => AnimalKingdom(
        id: json['id'].toString(),
        kingdomName: json['kingdomName'] as String? ?? '',
      );
}

class AnimalType {
  final String id;
  final String typeName;
  final String kingdomId;

  AnimalType({required this.id, required this.typeName, required this.kingdomId});

  factory AnimalType.fromJson(Map<String, dynamic> json) => AnimalType(
        id: json['id'].toString(),
        typeName: json['typeName'] as String? ?? '',
        kingdomId: json['kingdomId'].toString(),
      );
}

class Breed {
  final String id;
  final String breedName;
  final String animalTypeId;

  Breed({required this.id, required this.breedName, required this.animalTypeId});

  factory Breed.fromJson(Map<String, dynamic> json) => Breed(
        id: json['id'].toString(),
        breedName: json['breedName'] as String? ?? '',
        animalTypeId: json['animalTypeId'].toString(),
      );
}

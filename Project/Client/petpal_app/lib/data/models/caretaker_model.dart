const int kTypePersonId = 1;
const int kTypeAccommodationId = 2;

class Caretaker {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String address;
  final String description;
  final String caretakerTitle;
  final String typeId;
  final String typeName;
  final String? image;
  bool isFavorite;
  String? favoriteId;

  Caretaker({
    required this.id, required this.firstName, required this.lastName,
    required this.phoneNumber, required this.email, required this.address,
    required this.description, required this.caretakerTitle,
    required this.typeId, required this.typeName,
    this.image, this.isFavorite = false, this.favoriteId,
  });

  String get fullName => '$firstName $lastName'.trim();
  bool get isAccommodation => typeId == kTypeAccommodationId.toString();

  factory Caretaker.fromJson(Map<String, dynamic> json) => Caretaker(
    id: json['id'].toString(),
    firstName: json['firstName'] as String? ?? '',
    lastName: json['lastName'] as String? ?? '',
    phoneNumber: json['phoneNumber'] as String? ?? '',
    email: json['email'] as String? ?? '',
    address: json['address'] as String? ?? '',
    description: json['description'] as String? ?? '',
    caretakerTitle: json['caretakerTitle'] as String? ?? '',
    typeId: json['typeId']?.toString() ?? '',
    typeName: json['typeName'] as String? ?? '',
    image: json['image'] as String?,
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'email': email,
      'address': address,
      'description': description,
      'caretakerTitle': caretakerTitle,
      'typeId': int.tryParse(typeId) ?? kTypePersonId,
    };
    if (image != null && image!.isNotEmpty) map['image'] = image;
    return map;
  }
}

enum PetTopiaType { accommodation, caretaker }

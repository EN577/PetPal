import 'package:petpal_app/data/models/accomodation_model.dart';

class PetTopiaAppointment {
  final String id;
  final String title;
  final String placeName;
  final DateTime checkIn;
  final DateTime checkOut;
  final String petName;
  final String petId;
  final String? petImage; 
  final PetTopiaType type;
  final String notes;
  final String contactPhone;
  final String contactEmail;

  PetTopiaAppointment({
    required this.id,
    required this.title,
    required this.placeName,
    required this.checkIn,
    required this.checkOut,
    required this.petName,
    required this.petId,
    this.petImage,
    required this.type,
    this.notes = '',
    this.contactPhone = '',
    this.contactEmail = '',
  });
}

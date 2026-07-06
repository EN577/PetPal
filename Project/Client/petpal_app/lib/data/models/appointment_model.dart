import 'package:flutter/material.dart' show TimeOfDay;

class Appointment {
  final String id;
  final String title;
  final String hospitalName;
  final String hospitalId;
  final DateTime date;
  final TimeOfDay appointmentTime;
  final String petName;
  final String petId;
  final String? petImage;
  final String description;
  final String companionName;
  final String contactPhone;
  final String contactEmail;

  Appointment({
    required this.id,
    required this.title,
    required this.hospitalName,
    required this.hospitalId,
    required this.date,
    required this.appointmentTime,
    required this.petName,
    required this.petId,
    this.petImage,
    this.description = '',
    this.companionName = '',
    this.contactPhone = '',
    this.contactEmail = '',
  });
}

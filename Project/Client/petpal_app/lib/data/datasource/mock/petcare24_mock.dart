import 'package:flutter/material.dart' show TimeOfDay;
import 'package:petpal_app/data/models/appointment_model.dart';
import 'package:petpal_app/data/models/hospital_model.dart';

class PetCareMock {
  static List<Hospital> hospitals = [
    Hospital(id: '1', name: 'Medivet Valladolid',
        address: 'C/ Pelícano, 6', city: 'Valladolid',
        phone: '983 203 108', email: 'valladolid@medivet.es',
        rating: 4.5, isFavorite: true),
    Hospital(id: '2', name: 'Hospital Veterinario UCV',
        address: 'Avda. de los Naranjos, s/n', city: 'Valencia',
        phone: '963 877 500', email: 'hv@ucv.es', rating: 4.8),
    Hospital(id: '3', name: 'Clínica Veterinaria Retiro',
        address: 'C/ Narváez, 22', city: 'Madrid',
        phone: '915 740 320', email: 'info@veterinarioretiro.es', rating: 4.3),
  ];

  static List<Appointment> appointments = [
    Appointment(
      id: '1', title: 'Revisión anual',
      hospitalName: 'Medivet Valladolid', hospitalId: '1',
      date: DateTime.now().add(const Duration(days: 5)),
      appointmentTime: const TimeOfDay(hour: 10, minute: 30),
      petName: 'Rocky', petId: 'pet1',
      description: 'Revisión general y vacunas pendientes.',
      companionName: 'Carlos García',
      contactPhone: '+34 611 000 111', contactEmail: 'carlos@email.es',
    ),
    Appointment(
      id: '2', title: 'Dentista',
      hospitalName: 'Clínica Veterinaria Retiro', hospitalId: '3',
      date: DateTime.now().subtract(const Duration(days: 15)),
      appointmentTime: const TimeOfDay(hour: 16, minute: 0),
      petName: 'Luna', petId: 'pet2',
      description: 'Limpieza dental completa.',
      companionName: 'Ana López', contactPhone: '+34 622 000 222',
    ),
  ];
}

import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/data/models/caretaker_visit_model.dart';


class PetTopiaMock {
  static List<Caretaker> caretakers = [
    Caretaker(
      id: 'c1',
      firstName: 'Laura',
      lastName: 'Martínez',
      phoneNumber: '+34 611 234 567',
      email: 'laura.martinez@email.es',
      address: 'Madrid Centro, Madrid',
      description: 'Cuidadora profesional con 8 años de experiencia.',
      caretakerTitle: 'Full-Time Pet Sitter',
      typeId: kTypePersonId.toString(),
      typeName: 'PERSON',
    ),
    Caretaker(
      id: 'c2',
      firstName: 'Carlos',
      lastName: 'Ruiz',
      phoneNumber: '+34 622 345 678',
      email: 'carlos.ruiz@email.es',
      address: 'Salamanca, Madrid',
      description: 'Especialista en adiestramiento y cuidado de perros.',
      caretakerTitle: 'Dog Trainer & Sitter',
      typeId: kTypePersonId.toString(),
      typeName: 'PERSON',
    ),
  ];

  static List<Caretaker> accommodations = [
    Caretaker(
      id: 'a1',
      firstName: 'Hotel',
      lastName: 'Patas Felices',
      phoneNumber: '+34 910 123 456',
      email: 'info@patasfelices.es',
      address: 'Calle del Bosque 12, Madrid',
      description: 'Un refugio de lujo para tu mascota con amplias instalaciones.',
      caretakerTitle: 'Luxury Pet Hotel',
      typeId: kTypeAccommodationId.toString(),
      typeName: 'ACCOMMODATION',
      isFavorite: true,
    ),
    Caretaker(
      id: 'a2',
      firstName: 'La Guarida',
      lastName: 'Animal',
      phoneNumber: '+34 932 456 789',
      email: 'contacto@laguarida.es',
      address: 'Avda. Primavera 45, Barcelona',
      description: 'Alojamiento familiar con ambiente hogareño.',
      caretakerTitle: 'Pet Boarding House',
      typeId: kTypeAccommodationId.toString(),
      typeName: 'ACCOMMODATION',
    ),
  ];

  static List<CaretakerVisit> visits = [];
}

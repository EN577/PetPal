import '../../models/pet_model.dart';

class PetsMock {
  static List<PetModel> getPets() {
    return [
      PetModel(
        id: '1',
        name: 'Compa Naranja',
        breedName: 'Siamés',
        animalTypeName: 'Gato',
      ),
      PetModel(
        id: '2',
        name: 'Thai',
        breedName: 'Siamés Cola Rota',
        animalTypeName: 'Gato',
      ),
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/data/repository/user_repository.dart';

class PetsProvider extends ChangeNotifier {
  final UserRepository repository;

  PetsProvider({required this.repository});

  List<PetModel> _pets = [];
  bool _isLoading = false;
  String? _error;

  List<PetModel> get pets => _pets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _pets = await repository.getMyPets();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPet(PetModel pet) async {
    try {
      final created = await repository.createPet(pet);
      _pets.add(created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePet(String id, PetModel pet) async {
    try {
      final updated = await repository.updatePet(id, pet);
      final idx = _pets.indexWhere((p) => p.id == id);
      if (idx >= 0) _pets[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePet(String id) async {
    try {
      await repository.deletePet(id);
      _pets.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  PetModel? getById(String id) {
    try {
      return _pets.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:petpal_app/data/datasource/sources/pettopia_remote.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/data/models/caretaker_visit_model.dart';
import 'package:petpal_app/data/models/favorite_caretaker_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/presentation/features/account/providers/pets_provider.dart';


class PetTopiaProvider extends ChangeNotifier {
  final PetTopiaRemoteDataSource _remote;
  final PetsProvider _petsProvider;

  PetTopiaProvider({
    required PetTopiaRemoteDataSource remote,
    required PetsProvider petsProvider,
  }) : _remote = remote,
       _petsProvider = petsProvider;

  List<Caretaker> _all = [];
  List<CaretakerVisit> _upcoming = [];
  List<CaretakerVisit> _history = [];
  List<FavoriteCaretaker> _favorites = [];

  bool _isLoading = false;
  String? _error;

  String _caretakerSearch = '';
  String _accommodationSearch = '';
  String _selectedCaretakerCity = '';
  String _selectedAccommodationCity = '';

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<CaretakerVisit> get history => _history;
  List<FavoriteCaretaker> get favorites => _favorites;
  List<PetModel> get userPets => _petsProvider.pets;

  List<CaretakerVisit> get upcoming => _upcoming
      .where(
        (v) =>
            v.status.toUpperCase() == 'PENDING' ||
            v.status.toUpperCase() == 'SCHEDULED',
      )
      .toList();

  String get selectedCaretakerCity => _selectedCaretakerCity;
  String get selectedAccommodationCity => _selectedAccommodationCity;

  List<Caretaker> get caretakers =>
      _all.where((c) => !c.isAccommodation).toList();
  List<Caretaker> get accommodations =>
      _all.where((c) => c.isAccommodation).toList();

  List<Caretaker> get filteredCaretakers => caretakers.where((c) {
    final q = _caretakerSearch.toLowerCase();
    final matchSearch =
        q.isEmpty ||
        c.fullName.toLowerCase().contains(q) ||
        c.address.toLowerCase().contains(q) ||
        c.caretakerTitle.toLowerCase().contains(q);
    final matchCity =
        _selectedCaretakerCity.isEmpty ||
        c.address.contains(_selectedCaretakerCity);
    return matchSearch && matchCity;
  }).toList();

  List<Caretaker> get filteredAccommodations => accommodations.where((a) {
    final q = _accommodationSearch.toLowerCase();
    final matchSearch =
        q.isEmpty ||
        a.fullName.toLowerCase().contains(q) ||
        a.address.toLowerCase().contains(q) ||
        a.caretakerTitle.toLowerCase().contains(q);
    final matchCity =
        _selectedAccommodationCity.isEmpty ||
        a.address.contains(_selectedAccommodationCity);
    return matchSearch && matchCity;
  }).toList();

  List<String> get caretakerCities =>
      caretakers
          .map((c) => c.address.split(',').last.trim())
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

  List<String> get accommodationCities =>
      accommodations
          .map((a) => a.address.split(',').last.trim())
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

  List<Caretaker> get favoriteCaretakers =>
      _all.where((c) => c.isFavorite && !c.isAccommodation).toList();

  List<Caretaker> get favoriteAccommodations =>
      _all.where((c) => c.isFavorite && c.isAccommodation).toList();

  Caretaker? getCaretakerForVisit(CaretakerVisit visit) {
    return _all.cast<Caretaker?>().firstWhere(
      (c) => c!.id == visit.caretakerId,
      orElse: () => null,
    );
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _remote.searchCaretakers(),
        _remote.getUpcomingVisits(),
        _remote.getVisitHistory(),
        _remote.getFavorites(),
      ]);
      _all = results[0] as List<Caretaker>;
      _upcoming = results[1] as List<CaretakerVisit>;
      _history = results[2] as List<CaretakerVisit>;
      _favorites = results[3] as List<FavoriteCaretaker>;
      _syncFavoriteFlags();
      await _autoCompleteExpired();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _autoCompleteExpired() async {
    final today = DateTime.now();
    final toComplete = _upcoming
        .where(
          (v) =>
              v.endDate.isBefore(today) &&
              (v.status.toUpperCase() == 'PENDING' ||
                  v.status.toUpperCase() == 'SCHEDULED'),
        )
        .toList();

    for (final visit in toComplete) {
      try {
        final updated = await _remote.updateVisitStatus(visit.id, 'COMPLETED');
        _upcoming.remove(visit);
        _history.insert(0, updated);
      } catch (_) {
      }
    }
  }

  void _syncFavoriteFlags() {
    final favIds = _favorites.map((f) => f.caretakerId).toSet();
    for (final c in _all) {
      final fav = _favorites.cast<FavoriteCaretaker?>().firstWhere(
        (f) => f!.caretakerId == c.id,
        orElse: () => null,
      );
      c.isFavorite = favIds.contains(c.id);
      c.favoriteId = fav?.id;
    }
  }

  void setCaretakerSearch(String q) {
    _caretakerSearch = q;
    notifyListeners();
  }

  void setAccommodationSearch(String q) {
    _accommodationSearch = q;
    notifyListeners();
  }

  void setCaretakerCity(String city) {
    _selectedCaretakerCity = city;
    notifyListeners();
  }

  void setAccommodationCity(String city) {
    _selectedAccommodationCity = city;
    notifyListeners();
  }

  Future<bool> bookVisit({
    required String caretakerId,
    required String petId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final visit = await _remote.bookVisit(
        caretakerId: caretakerId,
        petId: petId,
        startDate: startDate,
        endDate: endDate,
      );
      _upcoming.add(visit);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelVisit(String visitId) async {
    try {
      await _remote.cancelVisit(visitId);
      _upcoming.removeWhere((v) => v.id == visitId);
      _history.removeWhere((v) => v.id == visitId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleFavorite(Caretaker c) async {
    if (c.isFavorite && c.favoriteId != null) {
      try {
        await _remote.removeFavorite(c.favoriteId!);
        _favorites.removeWhere((f) => f.id == c.favoriteId);
        c.isFavorite = false;
        c.favoriteId = null;
        notifyListeners();
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    } else {
      try {
        final fav = await _remote.addFavorite(c.id);
        _favorites.add(fav);
        c.isFavorite = true;
        c.favoriteId = fav.id;
        notifyListeners();
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    }
  }

  void toggleCaretakerFavorite(Caretaker c) => toggleFavorite(c);
  void toggleAccommodationFavorite(Caretaker a) => toggleFavorite(a);

  Future<bool> createCaretaker(Caretaker c) async {
    try {
      final created = await _remote.createCaretaker(c);
      _all.add(created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCaretaker(String id, Caretaker c) async {
    try {
      final updated = await _remote.updateCaretaker(id, c);
      final idx = _all.indexWhere((x) => x.id == id);
      if (idx >= 0) _all[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCaretaker(String id) async {
    try {
      await _remote.deleteCaretaker(id);
      _all.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createAccommodation(Caretaker a) => createCaretaker(a);
  Future<bool> updateAccommodation(String id, Caretaker a) =>
      updateCaretaker(id, a);
  Future<bool> deleteAccommodation(String id) => deleteCaretaker(id);
}

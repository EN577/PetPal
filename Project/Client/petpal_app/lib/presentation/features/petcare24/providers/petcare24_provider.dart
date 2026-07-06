import 'package:flutter/material.dart';
import 'package:petpal_app/data/datasource/sources/petcare24_remote.dart';
import 'package:petpal_app/data/models/doctor_model.dart';
import 'package:petpal_app/data/models/doctor_visit_model.dart';
import 'package:petpal_app/data/models/favorite_clinic_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/features/account/providers/pets_provider.dart';


class PetCareProvider extends ChangeNotifier {
  final PetCare24RemoteDataSource _remote;
  final PetsProvider _petsProvider;

  PetCareProvider({
    required PetCare24RemoteDataSource remote,
    required PetsProvider petsProvider,
  }) : _remote = remote,
       _petsProvider = petsProvider;

  List<VetClinic> _clinics = [];
  List<Doctor> _doctors = [];
  List<DoctorVisit> _upcoming = [];
  List<DoctorVisit> _history = [];
  List<FavoriteClinic> _favorites = [];

  bool _isLoading = false;
  String? _error;
  String _clinicSearch = '';
  String _selectedCity = '';

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Doctor> get doctors => _doctors;
  List<DoctorVisit> get history => _history;
  String get selectedCity => _selectedCity;
  List<PetModel> get userPets => _petsProvider.pets;

  List<DoctorVisit> get upcoming => _upcoming
      .where(
        (v) =>
            v.status.toUpperCase() == 'PENDING' ||
            v.status.toUpperCase() == 'SCHEDULED',
      )
      .toList();

  List<FavoriteClinic> get favorites => _favorites;

  List<String> get cities {
    final set = _clinics.map((c) => c.city).toSet().toList()..sort();
    return set;
  }

  List<VetClinic> get filteredClinics => _clinics.where((c) {
    final matchSearch =
        _clinicSearch.isEmpty ||
        c.clinicName.toLowerCase().contains(_clinicSearch.toLowerCase()) ||
        c.address.toLowerCase().contains(_clinicSearch.toLowerCase());
    final matchCity = _selectedCity.isEmpty || c.city == _selectedCity;
    return matchSearch && matchCity;
  }).toList();

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _remote.searchClinics(),
        _remote.getUpcomingVisits(),
        _remote.getVisitHistory(),
        _remote.getFavorites(),
      ]);
      _clinics = results[0] as List<VetClinic>;
      _upcoming = results[1] as List<DoctorVisit>;
      _history = results[2] as List<DoctorVisit>;
      _favorites = results[3] as List<FavoriteClinic>;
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
    final now = DateTime.now();
    final toComplete = _upcoming
        .where(
          (v) =>
              v.visitDatetime.isBefore(now) &&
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
    final favClinicIds = _favorites.map((f) => f.clinicId).toSet();
    for (final clinic in _clinics) {
      final fav = _favorites.cast<FavoriteClinic?>().firstWhere(
        (f) => f!.clinicId == clinic.id,
        orElse: () => null,
      );
      clinic.isFavorite = favClinicIds.contains(clinic.id);
      clinic.favoriteId = fav?.id;
    }
  }

  void setClinicSearch(String q) {
    _clinicSearch = q;
    notifyListeners();
  }

  void setCity(String city) {
    _selectedCity = city;
    notifyListeners();
  }

  Future<void> searchClinics({String? keyword}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _clinics = await _remote.searchClinics(keyword: keyword);
      _syncFavoriteFlags();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDoctors(String clinicId) async {
    _isLoading = true;
    _doctors = [];
    notifyListeners();
    try {
      _doctors = await _remote.getDoctorsByClinic(clinicId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllDoctors() async {
    _isLoading = true;
    notifyListeners();
    try {
      _doctors = await _remote.getAllDoctors();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createDoctor(Doctor doctor) async {
    try {
      final created = await _remote.createDoctor(doctor);
      _doctors.add(created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDoctor(String id, Doctor doctor) async {
    try {
      final updated = await _remote.updateDoctor(id, doctor);
      final idx = _doctors.indexWhere((d) => d.id == id);
      if (idx >= 0) _doctors[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDoctor(String id) async {
    try {
      await _remote.deleteDoctor(id);
      _doctors.removeWhere((d) => d.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> bookVisit({
    required String doctorId,
    required String petId,
    required DateTime visitDateTime,
    required String observation,
  }) async {
    try {
      final visit = await _remote.bookVisit(
        doctorId: doctorId,
        petId: petId,
        visitDateTime: visitDateTime,
        observation: observation,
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

  Future<void> toggleFavorite(VetClinic clinic) async {
    if (clinic.isFavorite && clinic.favoriteId != null) {
      try {
        await _remote.removeFavorite(clinic.favoriteId!);
        _favorites.removeWhere((f) => f.id == clinic.favoriteId);
        clinic.isFavorite = false;
        clinic.favoriteId = null;
        notifyListeners();
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    } else {
      try {
        final fav = await _remote.addFavorite(clinic.id);
        _favorites.add(fav);
        clinic.isFavorite = true;
        clinic.favoriteId = fav.id;
        notifyListeners();
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    }
  }

  Future<void> loadAdminClinics() async {
    _isLoading = true;
    notifyListeners();
    try {
      _clinics = await _remote.adminListClinics();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createClinic(VetClinic clinic) async {
    try {
      final created = await _remote.createClinic(clinic);
      _clinics.add(created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateClinic(String id, VetClinic clinic) async {
    try {
      final updated = await _remote.updateClinic(id, clinic);
      final idx = _clinics.indexWhere((c) => c.id == id);
      if (idx >= 0) _clinics[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteClinic(String id) async {
    try {
      await _remote.deleteClinic(id);
      _clinics.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}

import 'package:petpal_app/core/network/api_client.dart';
import 'package:petpal_app/data/models/doctor_model.dart';
import 'package:petpal_app/data/models/doctor_visit_model.dart';
import 'package:petpal_app/data/models/favorite_clinic_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';

class PetCare24RemoteDataSource {
  final _client = ApiClient();
  static const String doctors = '/doctors';

  Future<List<VetClinic>> searchClinics({String? keyword}) async {
    final path = keyword != null && keyword.isNotEmpty
        ? '/vet-clinics?keyword=$keyword'
        : '/vet-clinics';
    return ApiClient.parseList(await _client.get(path))
        .map((e) => VetClinic.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<VetClinic> getClinicById(String id) async {
    return VetClinic.fromJson(
        ApiClient.parseResponse(await _client.get('/vet-clinics/$id')));
  }

  Future<List<VetClinic>> adminListClinics() async {
    return ApiClient.parseList(await _client.get('/vet-clinics/admin'))
        .map((e) => VetClinic.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<VetClinic> createClinic(VetClinic clinic) async =>
    VetClinic.fromJson(ApiClient.parseResponse(
        await _client.post('/vet-clinics', clinic.toJson())));

  Future<VetClinic> updateClinic(String id, VetClinic clinic) async =>
    VetClinic.fromJson(ApiClient.parseResponse(
        await _client.put('/vet-clinics/$id', clinic.toJson())));

  Future<void> deleteClinic(String id) async {
    final res = await _client.delete('/vet-clinics/$id');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<List<Doctor>> getDoctorsByClinic(String clinicId) async {
    final path = clinicId.isNotEmpty ? '/doctors?clinicId=$clinicId' : doctors;
    return ApiClient.parseList(await _client.get(path))
        .map((e) => Doctor.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Doctor>> getAllDoctors() async =>
    ApiClient.parseList(await _client.get(doctors))
        .map((e) => Doctor.fromJson(e as Map<String, dynamic>)).toList();

  Future<Doctor> createDoctor(Doctor doctor) async =>
    Doctor.fromJson(ApiClient.parseResponse(await _client.post(doctors, {
      'firstName': doctor.firstName, 'lastName': doctor.lastName,
      'clinicId': int.parse(doctor.clinicId),
    })));

  Future<Doctor> updateDoctor(String id, Doctor doctor) async =>
    Doctor.fromJson(ApiClient.parseResponse(await _client.put('/doctors/$id', {
      'firstName': doctor.firstName, 'lastName': doctor.lastName,
      'clinicId': int.parse(doctor.clinicId),
    })));

  Future<void> deleteDoctor(String id) async {
    final res = await _client.delete('/doctors/$id');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<DoctorVisit> bookVisit({
    required String doctorId, required String petId,
    required DateTime visitDateTime, required String observation,
  }) async {
    final res = await _client.post('/doctor-visits', {
      'doctorId': int.parse(doctorId), 'petId': int.parse(petId),
      'visitDateTime': visitDateTime.toUtc().toIso8601String(),
      'observation': observation,
    });
    return DoctorVisit.fromJson(ApiClient.parseResponse(res));
  }

  Future<List<DoctorVisit>> getUpcomingVisits() async =>
    ApiClient.parseList(await _client.get('/doctor-visits'))
        .map((e) => DoctorVisit.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<DoctorVisit>> getVisitHistory() async =>
    ApiClient.parseList(await _client.get('/doctor-visits/history'))
        .map((e) => DoctorVisit.fromJson(e as Map<String, dynamic>)).toList();

  Future<void> cancelVisit(String id) async {
    final res = await _client.delete('/doctor-visits/$id');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<DoctorVisit> updateVisitStatus(String id, String status) async {
    final res = await _client.put('/doctor-visits/$id/status', {'status': status});
    return DoctorVisit.fromJson(ApiClient.parseResponse(res));
  }

  Future<List<FavoriteClinic>> getFavorites() async =>
    ApiClient.parseList(await _client.get('/favorites/clinics'))
        .map((e) => FavoriteClinic.fromJson(e as Map<String, dynamic>)).toList();

  Future<FavoriteClinic> addFavorite(String clinicId) async =>
    FavoriteClinic.fromJson(ApiClient.parseResponse(
        await _client.post('/favorites/clinics', {'clinicId': int.parse(clinicId)})));

  Future<void> removeFavorite(String favoriteId) async {
    final res = await _client.delete('/favorites/clinics/$favoriteId');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }
}

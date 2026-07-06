import 'package:petpal_app/core/network/api_client.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/data/models/caretaker_visit_model.dart';
import 'package:petpal_app/data/models/favorite_caretaker_model.dart';

class PetTopiaRemoteDataSource {
  final _client = ApiClient();

  Future<List<Caretaker>> searchCaretakers({String? keyword, String? typeId}) async {
    String path = '/caretakers?';
    if (keyword != null && keyword.isNotEmpty) path += 'keyword=$keyword&';
    if (typeId != null && typeId.isNotEmpty) path += 'typeId=$typeId&';
    return ApiClient.parseList(await _client.get(path))
        .map((e) => Caretaker.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Caretaker> getCaretakerById(String id) async =>
    Caretaker.fromJson(ApiClient.parseResponse(await _client.get('/caretakers/$id')));

  Future<Caretaker> createCaretaker(Caretaker c) async =>
    Caretaker.fromJson(ApiClient.parseResponse(
        await _client.post('/caretakers', c.toJson())));

  Future<Caretaker> updateCaretaker(String id, Caretaker c) async =>
    Caretaker.fromJson(ApiClient.parseResponse(
        await _client.put('/caretakers/$id', c.toJson())));

  Future<void> deleteCaretaker(String id) async {
    final res = await _client.delete('/caretakers/$id');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<CaretakerVisit> bookVisit({
    required String caretakerId, required String petId,
    required DateTime startDate, required DateTime endDate,
  }) async {
    final res = await _client.post('/caretaker-visits', {
      'caretakerId': int.parse(caretakerId), 'petId': int.parse(petId),
      'startDate': _localDate(startDate), 'endDate': _localDate(endDate),
    });
    return CaretakerVisit.fromJson(ApiClient.parseResponse(res));
  }

  Future<List<CaretakerVisit>> getUpcomingVisits() async =>
    ApiClient.parseList(await _client.get('/caretaker-visits'))
        .map((e) => CaretakerVisit.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<CaretakerVisit>> getVisitHistory() async =>
    ApiClient.parseList(await _client.get('/caretaker-visits/history'))
        .map((e) => CaretakerVisit.fromJson(e as Map<String, dynamic>)).toList();

  Future<void> cancelVisit(String id) async {
    final res = await _client.delete('/caretaker-visits/$id');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  Future<CaretakerVisit> updateVisitStatus(String id, String status) async {
    final res = await _client.put('/caretaker-visits/$id/status', {'status': status});
    return CaretakerVisit.fromJson(ApiClient.parseResponse(res));
  }

  Future<List<FavoriteCaretaker>> getFavorites() async =>
    ApiClient.parseList(await _client.get('/favorites/caretakers'))
        .map((e) => FavoriteCaretaker.fromJson(e as Map<String, dynamic>)).toList();

  Future<FavoriteCaretaker> addFavorite(String caretakerId) async =>
    FavoriteCaretaker.fromJson(ApiClient.parseResponse(
        await _client.post('/favorites/caretakers', {'caretakerId': int.parse(caretakerId)})));

  Future<void> removeFavorite(String favoriteId) async {
    final res = await _client.delete('/favorites/caretakers/$favoriteId');
    if (res.statusCode != 204) ApiClient.parseResponse(res);
  }

  static String _localDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

import 'package:petpal_app/core/network/api_client.dart';
import 'package:petpal_app/data/models/animal_models.dart';
import 'package:petpal_app/data/models/article_model.dart';
import 'package:petpal_app/data/models/auth_response_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/data/models/user_model.dart';


class UserRemoteDataSource {
  final _client = ApiClient();

  Future<AuthResponseModel> login(String email, String password) async {
    final response = await _client.postPublic('/login', {
      'email': email,
      'password': password,
    });
    final data = ApiClient.parseResponse(response);
    return AuthResponseModel.fromJson(data);
  }

  Future<AuthResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final response = await _client.postPublic('/register', {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
    });
    final data = ApiClient.parseResponse(response);
    return AuthResponseModel.fromJson(data);
  }

  Future<void> logout(String refreshToken) async {
    await _client.post('/logout', {'refreshToken': refreshToken});
  }

  Future<UserModel> getSelf() async {
    final response = await _client.get('/users/self');
    final data = ApiClient.parseResponse(response);
    return UserModel.fromJson(data);
  }

  Future<UserModel> updateSelf({
    String? firstName,
    String? lastName,
    String? email,
    String? image,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    if (email != null) body['email'] = email;
    if (image != null) body['image'] = image;
    final response = await _client.put('/users/self', body);
    ApiClient.parseResponse(response);
    return getSelf();
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final response = await _client.put('/users/self/password', {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
    ApiClient.parseResponse(response);
  }

  Future<List<PetModel>> getMyPets() async {
    final response = await _client.get('/pets');
    final list = ApiClient.parseList(response);
    return list.map((e) => PetModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PetModel> createPet(PetModel pet) async {
    final response = await _client.post('/pets', pet.toCreateJson());
    final data = ApiClient.parseResponse(response);
    return PetModel.fromJson(data);
  }

  Future<PetModel> updatePet(String petId, PetModel pet) async {
    final response = await _client.put('/pets/$petId', pet.toCreateJson());
    final data = ApiClient.parseResponse(response);
    return PetModel.fromJson(data);
  }

  Future<void> deletePet(String petId) async {
    final response = await _client.delete('/pets/$petId');
    if (response.statusCode != 204) ApiClient.parseResponse(response);
  }

  Future<List<AnimalKingdom>> getKingdoms() async {
    final response = await _client.get('/public/animal-kingdoms');
    final list = ApiClient.parseList(response);
    return list.map((e) => AnimalKingdom.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<AnimalType>> getAnimalTypes({String? kingdomId}) async {
    final path = kingdomId != null
        ? '/public/animal-types?kingdomId=$kingdomId'
        : '/public/animal-types';
    final response = await _client.get(path);
    final list = ApiClient.parseList(response);
    return list.map((e) => AnimalType.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Breed>> getBreeds({String? animalTypeId}) async {
    final path = animalTypeId != null
        ? '/public/breeds?animalTypeId=$animalTypeId'
        : '/public/breeds';
    final response = await _client.get(path);
    final list = ApiClient.parseList(response);
    return list.map((e) => Breed.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Article>> getArticles({
    String? animalTypeId,
    String? keyword,
  }) async {
    String path = '/articles?';
    if (animalTypeId != null) path += 'animalTypeId=$animalTypeId&';
    if (keyword != null && keyword.isNotEmpty) path += 'keyword=$keyword&';
    final response = await _client.get(path);
    final list = ApiClient.parseList(response);
    return list
        .map((e) => Article.fromSummaryJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Article> getArticleById(String id) async {
    final response = await _client.get('/articles/$id');
    final data = ApiClient.parseResponse(response);
    return Article.fromJson(data);
  }

  Future<Article> createArticle(Article article) async {
    final response = await _client.post('/articles', article.toJson());
    final data = ApiClient.parseResponse(response);
    return Article.fromJson(data);
  }

  Future<Article> updateArticle(String id, Article article) async {
    final response = await _client.put('/articles/$id', article.toJson());
    final data = ApiClient.parseResponse(response);
    return Article.fromJson(data);
  }

  Future<void> deleteArticle(String id) async {
    final response = await _client.delete('/articles/$id');
    if (response.statusCode != 204) ApiClient.parseResponse(response);
  }
}

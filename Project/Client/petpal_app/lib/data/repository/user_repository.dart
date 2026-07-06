import 'package:petpal_app/data/datasource/sources/user_remote.dart';
import 'package:petpal_app/data/models/animal_models.dart';
import 'package:petpal_app/data/models/article_model.dart';
import 'package:petpal_app/data/models/auth_response_model.dart';
import 'package:petpal_app/data/models/pet_model.dart';
import 'package:petpal_app/data/models/user_model.dart';

class UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepository({required this.remoteDataSource});

  Future<AuthResponseModel> loginUser(String email, String password) =>
      remoteDataSource.login(email, password);
  Future<AuthResponseModel> registerUser(
          String firstName, String lastName, String email, String password) =>
      remoteDataSource.register(
          firstName: firstName, lastName: lastName, email: email, password: password);
  Future<void> logoutUser(String refreshToken) =>
      remoteDataSource.logout(refreshToken);

  Future<UserModel> getSelf() => remoteDataSource.getSelf();
  Future<UserModel> updateSelf(
          {String? firstName, String? lastName, String? email, String? image}) =>
      remoteDataSource.updateSelf(
          firstName: firstName, lastName: lastName, email: email, image: image);
  Future<void> changePassword(
          {required String oldPassword, required String newPassword}) =>
      remoteDataSource.changePassword(
          oldPassword: oldPassword, newPassword: newPassword);

  Future<List<PetModel>> getMyPets() => remoteDataSource.getMyPets();
  Future<PetModel> createPet(PetModel pet) => remoteDataSource.createPet(pet);
  Future<PetModel> updatePet(String id, PetModel pet) =>
      remoteDataSource.updatePet(id, pet);
  Future<void> deletePet(String id) => remoteDataSource.deletePet(id);

  Future<List<AnimalKingdom>> getKingdoms() => remoteDataSource.getKingdoms();
  Future<List<AnimalType>> getAnimalTypes({String? kingdomId}) =>
      remoteDataSource.getAnimalTypes(kingdomId: kingdomId);
  Future<List<Breed>> getBreeds({String? animalTypeId}) =>
      remoteDataSource.getBreeds(animalTypeId: animalTypeId);

  Future<List<Article>> getArticles(
          {String? animalTypeId, String? keyword}) =>
      remoteDataSource.getArticles(
          animalTypeId: animalTypeId, keyword: keyword);
  Future<Article> getArticleById(String id) =>
      remoteDataSource.getArticleById(id);
  Future<Article> createArticle(Article a) =>
      remoteDataSource.createArticle(a);
  Future<Article> updateArticle(String id, Article a) =>
      remoteDataSource.updateArticle(id, a);
  Future<void> deleteArticle(String id) => remoteDataSource.deleteArticle(id);
}

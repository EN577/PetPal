import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/animal_models.dart';
import 'package:petpal_app/data/models/article_model.dart';
import 'package:petpal_app/data/repository/user_repository.dart';


class PetPalPediaProvider extends ChangeNotifier {
  final UserRepository repository;

  PetPalPediaProvider({required this.repository});

  List<Article> _articles = [];
  List<AnimalType> _animalTypes = [];
  bool _isLoading = false;
  String? _error;

  String _searchQuery = '';
  final Set<String> _selectedAnimalTypeIds = {};

  List<Article> get articles => _articles;
  List<AnimalType> get animalTypes => _animalTypes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Set<String> get selectedAnimalTypes => Set.unmodifiable(_selectedAnimalTypeIds);
  bool get hasFilter => _selectedAnimalTypeIds.isNotEmpty;

  List<Article> get filteredArticles {
    return _articles.where((a) {
      final matchesSearch = _searchQuery.isEmpty ||
          a.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          a.subtitle.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesType = _selectedAnimalTypeIds.isEmpty ||
          _selectedAnimalTypeIds.contains(a.animalTypeId);
      return matchesSearch && matchesType;
    }).toList();
  }

  List<String> get selectedAnimalTypeNames {
    return _selectedAnimalTypeIds.map((id) {
      final type = _animalTypes.firstWhere(
        (t) => t.id == id,
        orElse: () => AnimalType(id: id, typeName: id, kingdomId: ''),
      );
      return type.typeName;
    }).toList();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final futures = await Future.wait([
        repository.getAnimalTypes(),
        repository.getArticles(),
      ]);
      _animalTypes = futures[0] as List<AnimalType>;
      _articles = futures[1] as List<Article>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Article> getArticleFull(Article summary) async {
    if (summary.content.isNotEmpty) return summary;
    final cached = _articles.cast<Article?>().firstWhere(
      (a) => a!.id == summary.id && a.content.isNotEmpty,
      orElse: () => null,
    );
    if (cached != null) return cached;
    final full = await repository.getArticleById(summary.id);
    final idx = _articles.indexWhere((a) => a.id == full.id);
    if (idx >= 0) {
      _articles[idx] = full;
      notifyListeners();
    }
    return full;
  }

  void setSearch(String query) { _searchQuery = query; notifyListeners(); }

  void toggleAnimalType(String typeId) {
    if (_selectedAnimalTypeIds.contains(typeId)) {
      _selectedAnimalTypeIds.remove(typeId);
    } else {
      _selectedAnimalTypeIds.add(typeId);
    }
    notifyListeners();
  }

  void removeAnimalType(String typeId) {
    _selectedAnimalTypeIds.remove(typeId);
    notifyListeners();
  }

  void clearFilters() {
    _selectedAnimalTypeIds.clear();
    notifyListeners();
  }

  Future<bool> addArticle(Article article) async {
    try {
      final created = await repository.createArticle(article);
      _articles.add(created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateArticle(Article updated) async {
    try {
      final result = await repository.updateArticle(updated.id, updated);
      final idx = _articles.indexWhere((a) => a.id == updated.id);
      if (idx >= 0) _articles[idx] = result;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteArticle(String id) async {
    try {
      await repository.deleteArticle(id);
      _articles.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}

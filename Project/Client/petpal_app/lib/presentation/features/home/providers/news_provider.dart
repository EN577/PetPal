import 'package:flutter/material.dart';
import 'package:petpal_app/data/datasource/sources/gnews_remote.dart';
import 'package:petpal_app/data/models/news_model.dart';


class NewsProvider extends ChangeNotifier {
  final GNewsRemoteDataSource _remote;

  NewsProvider({required GNewsRemoteDataSource remote}) : _remote = remote;

  List<News> _articles = [];
  bool _isLoading = false;
  String? _error;
  DateTime? _lastLoaded;

  List<News> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasArticles => _articles.isNotEmpty;

  Future<void> loadNews({bool forceRefresh = false}) async {
    final now = DateTime.now();
    final cacheStale = _lastLoaded == null ||
        now.difference(_lastLoaded!).inMinutes > 30;

    if (!forceRefresh && !cacheStale && _articles.isNotEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _articles = await _remote.fetchAnimalNews(max: 10);
      _lastLoaded = DateTime.now();
    } catch (e) {
      _error = _parseError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _parseError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'Sin conexión a internet. Comprueba tu red.';
    }
    if (msg.contains('429')) {
      return 'Límite de peticiones alcanzado. Inténtalo más tarde.';
    }
    if (msg.contains('401') || msg.contains('403')) {
      return 'API key inválida. Verifica la configuración de GNews.';
    }
    return 'No se pudieron cargar las noticias.';
  }
}

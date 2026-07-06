import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:petpal_app/data/models/news_model.dart';


const String kGNewsApiKey = '25a0ee1f49216f9151af86d6760ddae9';

const String _kBaseUrl = 'https://gnews.io/api/v4';

class GNewsRemoteDataSource {
  final _client = http.Client();

  Future<List<News>> fetchAnimalNews({int max = 10}) async {
    const query = 'mascotas OR perros OR gatos OR animales';
    final uri = Uri.parse(
      '$_kBaseUrl/search'
      '?q=${Uri.encodeQueryComponent(query)}'
      '&lang=es'
      '&max=$max'
      '&sortby=publishedAt'
      '&nullable=image'
      '&apikey=$kGNewsApiKey',
    );

    final response = await _client.get(uri, headers: {
      'Accept': 'application/json',
    });

    if (response.statusCode != 200) {
      throw GNewsException(
          response.statusCode, _extractMessage(response.body));
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final articles = body['articles'] as List<dynamic>? ?? [];

    final List<News> all = articles
        .map((e) => News.fromGNewsJson(e as Map<String, dynamic>))
        .where((n) => n.title.isNotEmpty)
        .toList();

    return _deduplicate(all);
  }

  List<News> _deduplicate(List<News> articles) {
    final seen = <String>{};
    final result = <News>[];
    for (final article in articles) {
      final key = _titleKey(article.title);
      if (!seen.contains(key)) {
        seen.add(key);
        result.add(article);
      }
    }
    return result;
  }

  String _titleKey(String title) {
    final words = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sáéíóúüñ]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(8)
        .toList();
    return words.join(' ');
  }

  String _extractMessage(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      return decoded['message']?.toString() ?? 'Error desconocido';
    } catch (_) {
      return 'Error al conectar con GNews';
    }
  }
}

class GNewsException implements Exception {
  final int statusCode;
  final String message;
  GNewsException(this.statusCode, this.message);

  @override
  String toString() => 'GNewsException($statusCode): $message';
}

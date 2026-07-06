import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:petpal_app/core/utils/session_manager.dart';

/// URL base de la API.
/// - Emulador Android: usa 10.0.2.2 (que apunta al localhost del PC)
/// - Dispositivo físico en la misma red WiFi: usa la IP local del PC
//const String kBaseUrl = 'http://10.0.2.2:8080/api';
const String kBaseUrl = 'http://192.168.0.23:8080/api';

const String appJson = 'application/json';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final _session = SessionManager();
  final _httpClient = http.Client();

  Future<Map<String, String>> _authHeaders() async {
    final token = await _session.getAccessToken();
    return {
      'Content-Type': appJson,
      'Accept': appJson,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, String> get _publicHeaders => {
        'Content-Type': appJson,
        'Accept': appJson,
      };

  Future<http.Response> get(String path) async {
    return _withRefresh(() async {
      final headers = await _authHeaders();
      return _httpClient.get(Uri.parse('$kBaseUrl$path'), headers: headers);
    });
  }

  Future<http.Response> postPublic(String path, Map<String, dynamic> body) {
    return _httpClient.post(
      Uri.parse('$kBaseUrl$path'),
      headers: _publicHeaders,
      body: jsonEncode(body),
    );
  }

  Future<http.Response> post(String path, Map<String, dynamic> body) async {
    return _withRefresh(() async {
      final headers = await _authHeaders();
      return _httpClient.post(
        Uri.parse('$kBaseUrl$path'),
        headers: headers,
        body: jsonEncode(body),
      );
    });
  }

  Future<http.Response> put(String path, Map<String, dynamic> body) async {
    return _withRefresh(() async {
      final headers = await _authHeaders();
      return _httpClient.put(
        Uri.parse('$kBaseUrl$path'),
        headers: headers,
        body: jsonEncode(body),
      );
    });
  }

  Future<http.Response> delete(String path) async {
    return _withRefresh(() async {
      final headers = await _authHeaders();
      return _httpClient.delete(Uri.parse('$kBaseUrl$path'), headers: headers);
    });
  }

  Future<http.Response> _withRefresh(
      Future<http.Response> Function() call) async {
    final response = await call();
    if (response.statusCode != 401) return response;
    final refreshed = await _tryRefresh();
    if (!refreshed) {
      await _session.logout();
      throw ApiException(401, 'Sesión expirada. Por favor, inicia sesión de nuevo.');
    }
    return call();
  }

  Future<bool> _tryRefresh() async {
    final refreshToken = await _session.getRefreshToken();
    if (refreshToken == null) return false;
    try {
      final response = await _httpClient.post(
        Uri.parse('$kBaseUrl/refresh?refreshToken=$refreshToken'),
        headers: _publicHeaders,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final newToken = data['token'] as String?;
        if (newToken != null) {
          await _session.updateAccessToken(newToken);
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  /// Decodifica el body como Map. Lanza ApiException si status >= 300.
  static Map<String, dynamic> parseResponse(http.Response response) {
    if (response.statusCode >= 300) {
      String message = 'Error ${response.statusCode}';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['message'] != null) {
          message = body['message'].toString();
        }
      } catch (_) {}
      throw ApiException(response.statusCode, message);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Extrae una lista del body de forma robusta:
  /// - Si el body es una List directa → la usa tal cual
  /// - Si el body es un Map con 'content' (Slice paginado) → usa body['content']
  /// - Si el body es un Map sin 'content' → lista vacía
  /// Esto cubre el bug donde algunos endpoints devuelven List en vez de Slice.
  static List<dynamic> parseList(http.Response response) {
    if (response.statusCode >= 300) {
      String message = 'Error ${response.statusCode}';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['message'] != null) {
          message = body['message'].toString();
        }
      } catch (_) {}
      throw ApiException(response.statusCode, message);
    }

    final decoded = jsonDecode(response.body);
    if (decoded is List) return decoded;
    if (decoded is Map) {
      final content = decoded['content'];
      if (content is List) return content;
    }
    return [];
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:petpal_app/core/network/api_client.dart';


enum RefreshResult {
  refreshed, //El token se renovó correctamente y está activo
  networkError, // No hay conexión de red, seguimos con sesión activa y lo renovamos luego
  tokenExpired, // El token ha caducado o no es válido
}

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyAccessToken  = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyRememberMe   = 'remember_me';

  Future<void> saveTokens(
    String access,
    String? refresh, {
    bool remember = false,
  }) async {
    await _storage.write(key: _keyAccessToken, value: access);
    if (refresh != null) {
      await _storage.write(key: _keyRefreshToken, value: refresh);
    }
    await _storage.write(
        key: _keyRememberMe, value: remember ? 'true' : 'false');
  }

  Future<String?> getAccessToken() async =>
      _storage.read(key: _keyAccessToken);

  Future<String?> getRefreshToken() async =>
      _storage.read(key: _keyRefreshToken);

  Future<bool> hasSession() async {
    final remember = await _storage.read(key: _keyRememberMe);
    if (remember != 'true') return false;
    final refreshToken = await _storage.read(key: _keyRefreshToken);
    return refreshToken != null && refreshToken.isNotEmpty;
  }

  Future<void> updateAccessToken(String newToken) async {
    await _storage.write(key: _keyAccessToken, value: newToken);
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }

  Future<RefreshResult> tryRefreshOnStartup() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return RefreshResult.tokenExpired;
    }
    try {
      final response = await http
          .post(
            Uri.parse('$kBaseUrl/refresh?refreshToken=$refreshToken'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final newToken = data['token'] as String?;
        if (newToken != null && newToken.isNotEmpty) {
          await updateAccessToken(newToken);
          return RefreshResult.refreshed;
        }
      }
      if (response.statusCode == 401 || response.statusCode == 403 || response.statusCode == 404) {
        await logout();
        return RefreshResult.tokenExpired;
      }
      return RefreshResult.networkError;
    } on SocketException {
      return RefreshResult.networkError;
    } on TimeoutException {
      return RefreshResult.networkError;
    } catch (_) {
      return RefreshResult.networkError;
    }
  }
}

class TimeoutException implements Exception {}

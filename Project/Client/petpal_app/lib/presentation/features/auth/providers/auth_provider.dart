import 'package:flutter/material.dart';
import 'package:petpal_app/core/utils/session_manager.dart';
import 'package:petpal_app/data/models/user_model.dart';
import 'package:petpal_app/data/repository/user_repository.dart';


class AuthProvider extends ChangeNotifier {
  final UserRepository repository;
  final _session = SessionManager();
  static const String obligatoryField = 'Campo obligatorio';

  AuthProvider({required this.repository});

  final emailController           = TextEditingController();
  final passwordController        = TextEditingController();
  final nameController            = TextEditingController();
  final lastNameController        = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool rememberMe = false;
  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return obligatoryField;
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) return 'Email inválido';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return obligatoryField;
    if (value.length < 8) return 'Debe tener mínimo 8 caracteres';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Debe tener al menos 1 mayúscula';
    if (!RegExp(r'[a-z]').hasMatch(value)) return 'Debe tener al menos 1 minúscula';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'Debe tener al menos 1 número';
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Debe tener al menos 1 carácter especial';
    }
    return null;
  }

  String? validateNameOrLastName(String? value) {
    if (value == null || value.isEmpty) return obligatoryField;
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value != passwordController.text) return 'Las contraseñas no coinciden';
    return null;
  }

  void toggleRemember(bool? value) {
    rememberMe = value ?? false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await repository.loginUser(
        emailController.text.trim(),
        passwordController.text,
      );
      if (response.success && response.accessToken != null) {
        await _session.saveTokens(
          response.accessToken!,
          response.refreshToken,
          remember: rememberMe,
        );
        await _loadCurrentUser();
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _errorMessage = 'Credenciales incorrectas. Revisa tu email y contraseña.';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await repository.registerUser(
        nameController.text.trim(),
        lastNameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );

      if (response.success && response.accessToken != null) {
        await _session.saveTokens(
          response.accessToken!,
          response.refreshToken,
          remember: false,
        );
        await _loadCurrentUser();
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _errorMessage = 'No se pudo completar el registro. Inténtalo de nuevo.';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _session.getRefreshToken();
      if (refreshToken != null) {
        await repository.logoutUser(refreshToken);
      }
    } catch (_) {}
    await _session.logout();
    _currentUser = null;
    _clearControllers();
    notifyListeners();
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? image,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await repository.updateSelf(
        firstName: firstName,
        lastName: lastName,
        email: email,
        image: image,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      _currentUser = await repository.getSelf();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadUserIfLoggedIn() async {
    final hasSession = await _session.hasSession();
    if (hasSession) {
      await _loadCurrentUser();
    }
  }

  String _parseError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection refused')) {
      return 'Sin conexión con el servidor. Comprueba tu red.';
    }
    if (msg.contains('401') || msg.contains('403')) {
      return 'Credenciales incorrectas o sesión expirada.';
    }
    if (msg.contains('409') || msg.contains('already')) {
      return 'Este email ya está registrado.';
    }
    if (msg.contains('TimeoutException') || msg.contains('timeout')) {
      return 'El servidor tardó demasiado. Inténtalo de nuevo.';
    }
    if (msg.length < 120) return msg;
    return 'Ha ocurrido un error. Inténtalo de nuevo.';
  }

  void _clearControllers() {
    emailController.clear();
    passwordController.clear();
    nameController.clear();
    lastNameController.clear();
    confirmPasswordController.clear();
    rememberMe = false;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    lastNameController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}

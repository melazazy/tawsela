import 'package:flutter/foundation.dart';
import '../core/api/api_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;
  bool _initialized = false;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null && _token != null;
  bool get isVendor => _user?.isVendor ?? false;
  bool get isCustomer => _user?.isCustomer ?? false;

  Future<void> initialize() async {
    if (_initialized) return;
    await _api.loadToken();
    _token = await _api.getToken();

    if (_token != null) {
      try {
        final response = await _api.get('/auth/me');
        _user = UserModel.fromJson(response['user']);
      } catch (_) {
        _token = null;
        await _api.clearToken();
      }
    }

    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      _user = UserModel.fromJson(response['user']);
      _token = response['token'] as String;
      await _api.setToken(_token!);

      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phone,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/auth/register', body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'phone': phone,
        'role': role,
      });

      _user = UserModel.fromJson(response['user']);
      _token = response['token'] as String;
      await _api.setToken(_token!);

      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } catch (_) {}

    await _api.clearToken();
    _user = null;
    _token = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';
import '../../data/api/api_client.dart';
import '../../data/mock/health_data_repository.dart';

/// Authentication state enum
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Provider for managing authentication state
class AuthProvider extends ChangeNotifier {
  final ApiClient _apiClient;

  AuthState _state = AuthState.initial;
  String? _errorMessage;
  String? _token;
  String? _userId;
  String? _username;

  AuthProvider({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  // Getters
  AuthState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;
  String? get token => _token;
  String? get userId => _userId;
  String? get username => _username;

  /// Login with username and password
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.login(
        username: username,
        password: password,
      );

      if (response['token'] != null) {
        _token = response['token'];
        _userId = response['userId'];
        _username = response['username'];
        _state = AuthState.authenticated;
        
        // Enable remote API after successful login
        HealthDataRepository.useRemoteApi = true;
        
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Login failed';
        _state = AuthState.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _state = AuthState.error;
      notifyListeners();
      return false;
    }
  }

  /// Register new user
  Future<bool> register({
    required String username,
    required String password,
    String? email,
    String? phone,
  }) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.register(
        username: username,
        password: password,
        email: email,
        phone: phone,
      );

      if (response['id'] != null) {
        // Auto login after registration
        return await login(username: username, password: password);
      } else {
        _errorMessage = response['message'] ?? 'Registration failed';
        _state = AuthState.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _state = AuthState.error;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  void logout() {
    _apiClient.clearAuthToken();
    _token = null;
    _userId = null;
    _username = null;
    _state = AuthState.unauthenticated;
    
    // Disable remote API after logout
    HealthDataRepository.useRemoteApi = false;
    
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';
import '../../data/models/models.dart';
import '../../data/mock/health_data_repository.dart';
import 'auth_provider.dart';

class UserProfileProvider extends ChangeNotifier {
  final HealthDataRepository _repository;
  AuthProvider? _authProvider;
  bool _authProviderSet = false;
  UserProfile _profile = UserProfile();

  UserProfileProvider(this._repository) {
    _loadProfile();
  }

  /// Set auth provider to listen for login/logout events
  void setAuthProvider(AuthProvider authProvider) {
    // Prevent duplicate listener registration
    if (_authProviderSet) {
      // If already connected and user is authenticated, reload from API
      if (authProvider.isAuthenticated) {
        _loadProfile();
      }
      return;
    }
    
    _authProvider = authProvider;
    _authProvider!.addListener(_onAuthStateChanged);
    _authProviderSet = true;
    
    // If user is already authenticated when connecting, load from API now
    if (authProvider.isAuthenticated) {
      _loadProfile();
    }
  }

  void _onAuthStateChanged() {
    if (_authProvider != null && _authProvider!.isAuthenticated) {
      // Reload profile from remote API after successful login
      _loadProfile();
    }
  }

  @override
  void dispose() {
    if (_authProvider != null) {
      _authProvider!.removeListener(_onAuthStateChanged);
    }
    super.dispose();
  }

  UserProfile get profile => _profile;

  Future<void> _loadProfile() async {
    _profile = await _repository.getUserProfile();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _repository.saveUserProfile(profile);
    notifyListeners();
  }

  Future<void> updateProfileFields({
    String? name,
    int? age,
    Gender? gender,
    double? height,
    double? weight,
    double? targetWeight,
  }) async {
    _profile = _profile.copyWith(
      name: name,
      age: age,
      gender: gender,
      height: height,
      weight: weight,
      targetWeight: targetWeight,
    );
    await _repository.saveUserProfile(_profile);
    notifyListeners();
  }
}

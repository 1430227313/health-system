import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/server_config.dart';
import '../../data/api/api_client.dart';
import 'auth_provider.dart';

enum ConnectionTestResult {
  none,
  success,
  failure,
}

class SettingsProvider extends ChangeNotifier {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  ServerMode _mode = ServerMode.local;
  String _cloudUrl = '';
  String _localUrl = '';
  String _activeUrl = '';
  bool _isTesting = false;
  ConnectionTestResult _testResult = ConnectionTestResult.none;
  String? _errorMessage;

  SettingsProvider({
    required ApiClient apiClient,
    required SharedPreferences prefs,
  })  : _apiClient = apiClient,
        _prefs = prefs;

  ServerMode get mode => _mode;
  String get cloudUrl => _cloudUrl;
  String get localUrl => _localUrl;
  String get activeUrl => _activeUrl;
  bool get isTesting => _isTesting;
  ConnectionTestResult get testResult => _testResult;
  String? get errorMessage => _errorMessage;

  String get currentModeUrl {
    switch (_mode) {
      case ServerMode.cloud:
        return _cloudUrl;
      case ServerMode.local:
        return _localUrl;
    }
  }

  Future<void> init() async {
    final config = await ServerConfig.load(_prefs);
    _mode = config.mode;
    _cloudUrl = config.cloudUrl;
    _localUrl = config.localUrl;
    _activeUrl = config.activeUrl;
    _apiClient.updateBaseUrl(_activeUrl);
    notifyListeners();
  }

  void switchMode(ServerMode mode) {
    _mode = mode;
    _testResult = ConnectionTestResult.none;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> saveUrl(
    String url, {
    AuthProvider? authProvider,
  }) async {
    _errorMessage = null;

    try {
      final previousActiveUrl = _activeUrl;
      final config = await ServerConfig.save(
        prefs: _prefs,
        mode: _mode,
        url: url,
      );

      _cloudUrl = config.cloudUrl;
      _localUrl = config.localUrl;
      _activeUrl = config.activeUrl;
      _apiClient.updateBaseUrl(_activeUrl);
      _testResult = ConnectionTestResult.none;

      final urlChanged = previousActiveUrl != _activeUrl;
      if (urlChanged && authProvider?.isAuthenticated == true) {
        authProvider!.logout();
      }

      notifyListeners();
      return true;
    } on FormatException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> testConnection([String? url]) async {
    _isTesting = true;
    _testResult = ConnectionTestResult.none;
    _errorMessage = null;
    notifyListeners();

    final testUrl = url ?? currentModeUrl;
    final previousUrl = _apiClient.baseUrl;

    try {
      ServerConfig.validateUrl(ServerConfig.normalizeUrl(testUrl));
      _apiClient.updateBaseUrl(testUrl);
      final success = await _apiClient.testConnection();
      _testResult =
          success ? ConnectionTestResult.success : ConnectionTestResult.failure;
      if (!success) {
        _errorMessage = '无法连接到服务器，请检查地址和网络';
      }
    } on FormatException catch (e) {
      _testResult = ConnectionTestResult.failure;
      _errorMessage = e.message;
    } catch (_) {
      _testResult = ConnectionTestResult.failure;
      _errorMessage = '连接测试失败，请稍后重试';
    } finally {
      _apiClient.updateBaseUrl(previousUrl);
      _isTesting = false;
      notifyListeners();
    }
  }

  void clearTestResult() {
    _testResult = ConnectionTestResult.none;
    _errorMessage = null;
    notifyListeners();
  }
}

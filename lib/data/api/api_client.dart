import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/server_config.dart';
import '../models/models.dart';
import 'api_constants.dart';

class ApiClient {
  String _baseUrl;
  final http.Client _client;
  String? _authToken;

  ApiClient({String? baseUrl, http.Client? client})
      : _baseUrl = baseUrl ?? ApiConstants.defaultBaseUrl,
        _client = client ?? http.Client();

  String get baseUrl => _baseUrl;

  void updateBaseUrl(String url) {
    _baseUrl = ServerConfig.normalizeUrl(url);
  }

  Future<bool> testConnection() async {
    try {
      final healthUri = ServerConfig.buildHealthCheckUrl(_baseUrl);
      final response = await _client
          .get(
            healthUri,
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  // ========== Auth APIs ==========

  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    String? email,
    String? phone,
  }) async {
    final response = await _post(ApiConstants.authRegister, {
      'username': username,
      'password': password,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
    });
    return response;
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await _post(ApiConstants.authLogin, {
      'username': username,
      'password': password,
    });
    if (response['token'] != null) {
      setAuthToken(response['token']);
    }
    return response;
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final response = await _post(ApiConstants.authRefresh, {
      'refreshToken': refreshToken,
    });
    if (response['token'] != null) {
      setAuthToken(response['token']);
    }
    return response;
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _post(ApiConstants.authPassword, {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
  }

  // ========== User Profile APIs ==========

  Future<UserProfile> getUserProfile() async {
    final response = await _get(ApiConstants.userProfile);
    return UserProfile.fromJson(response);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _post(ApiConstants.userProfileSave, profile.toJson());
  }

  // ========== Exercise Records APIs ==========

  Future<List<ExerciseRecord>> getExerciseRecords() async {
    final response = await _get(ApiConstants.exerciseRecords);
    final List<dynamic> data = response is List ? response : [];
    return data.map((e) => ExerciseRecord.fromJson(e)).toList();
  }

  Future<void> addExerciseRecord(ExerciseRecord record) async {
    await _post(ApiConstants.exerciseRecordCreate, record.toJson());
  }

  Future<void> updateExerciseRecord(ExerciseRecord record) async {
    await _post(ApiConstants.exerciseRecordUpdate(record.id), record.toJson());
  }

  Future<void> deleteExerciseRecord(String id) async {
    await _post(ApiConstants.exerciseRecordDelete(id), {});
  }

  // ========== Diet Records APIs ==========

  Future<List<DietRecord>> getDietRecords() async {
    final response = await _get(ApiConstants.dietRecords);
    final List<dynamic> data = response is List ? response : [];
    return data.map((e) => DietRecord.fromJson(e)).toList();
  }

  Future<void> addDietRecord(DietRecord record) async {
    await _post(ApiConstants.dietRecordCreate, record.toJson());
  }

  Future<void> updateDietRecord(DietRecord record) async {
    await _post(ApiConstants.dietRecordUpdate(record.id), record.toJson());
  }

  Future<void> deleteDietRecord(String id) async {
    await _post(ApiConstants.dietRecordDelete(id), {});
  }

  // ========== Statistics APIs ==========

  Future<DailyStats> getDailyStats(DateTime date) async {
    final queryParams = {'date': date.toIso8601String()};
    final response = await _get(ApiConstants.dailyStats, queryParams: queryParams);
    return DailyStats.fromJson(response);
  }

  Future<List<DailyStats>> getWeeklyStats() async {
    final response = await _get(ApiConstants.weeklyStats);
    final List<dynamic> data = response is List ? response : [];
    return data.map((e) => DailyStats.fromJson(e)).toList();
  }

  Future<List<DailyStats>> getMonthlyStats() async {
    final response = await _get(ApiConstants.monthlyStats);
    final List<dynamic> data = response is List ? response : [];
    return data.map((e) => DailyStats.fromJson(e)).toList();
  }

  Future<Map<String, int>> getExerciseTypeDistribution() async {
    final response = await _get(ApiConstants.exerciseDistribution);
    return Map<String, int>.from(response);
  }

  Future<Nutrients> getTotalNutrients() async {
    final response = await _get(ApiConstants.nutrientSummary);
    return Nutrients.fromJson(response);
  }

  // ========== Private Helper Methods ==========

  Future<dynamic> _get(String endpoint, {Map<String, String>? queryParams}) async {
    var uri = Uri.parse('$_baseUrl$endpoint');
    if (queryParams != null) {
      uri = uri.replace(queryParameters: queryParams);
    }

    final response = await _client.get(
      uri,
      headers: _headers,
    );

    return _handleResponse(response);
  }

  Future<dynamic> _post(String endpoint, Map<String, dynamic> data) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final response = await _client.post(
      uri,
      headers: _headers,
      body: json.encode(data),
    );

    return _handleResponse(response);
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return null;
      }
      return json.decode(response.body);
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'API Error: ${response.statusCode} - ${response.reasonPhrase}',
      );
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

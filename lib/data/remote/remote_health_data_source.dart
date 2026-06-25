import '../api/api_client.dart';
import '../models/models.dart';

class RemoteHealthDataSource {
  final ApiClient _apiClient;

  RemoteHealthDataSource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  // ========== User Profile APIs ==========

  Future<UserProfile> getUserProfile() async {
    return await _apiClient.getUserProfile();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _apiClient.saveUserProfile(profile);
  }

  // ========== Exercise Records APIs ==========

  Future<List<ExerciseRecord>> getExerciseRecords() async {
    return await _apiClient.getExerciseRecords();
  }

  Future<void> addExerciseRecord(ExerciseRecord record) async {
    await _apiClient.addExerciseRecord(record);
  }

  Future<void> updateExerciseRecord(ExerciseRecord record) async {
    await _apiClient.updateExerciseRecord(record);
  }

  Future<void> deleteExerciseRecord(String id) async {
    await _apiClient.deleteExerciseRecord(id);
  }

  // ========== Diet Records APIs ==========

  Future<List<DietRecord>> getDietRecords() async {
    return await _apiClient.getDietRecords();
  }

  Future<void> addDietRecord(DietRecord record) async {
    await _apiClient.addDietRecord(record);
  }

  Future<void> updateDietRecord(DietRecord record) async {
    await _apiClient.updateDietRecord(record);
  }

  Future<void> deleteDietRecord(String id) async {
    await _apiClient.deleteDietRecord(id);
  }

  // ========== Statistics APIs ==========

  Future<DailyStats> getDailyStats(DateTime date) async {
    return await _apiClient.getDailyStats(date);
  }

  Future<List<DailyStats>> getWeeklyStats() async {
    return await _apiClient.getWeeklyStats();
  }

  Future<List<DailyStats>> getMonthlyStats() async {
    return await _apiClient.getMonthlyStats();
  }

  Future<Map<ExerciseType, int>> getExerciseTypeDistribution() async {
    final Map<String, int> data = await _apiClient.getExerciseTypeDistribution();
    return data.map((key, value) => MapEntry(ExerciseType.values[int.parse(key)], value));
  }

  Future<Nutrients> getTotalNutrients() async {
    return await _apiClient.getTotalNutrients();
  }
}

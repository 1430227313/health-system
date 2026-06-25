import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../remote/remote_health_data_source.dart';

/// Repository that supports both local (SharedPreferences) and remote (API) data sources.
/// Set useRemoteApi = true to fetch data from backend, false to use local storage.
class HealthDataRepository {
  static const String _userProfileKey = 'user_profile';
  static const String _exerciseRecordsKey = 'exercise_records';
  static const String _dietRecordsKey = 'diet_records';

  final SharedPreferences _prefs;
  final RemoteHealthDataSource? _remoteDataSource;
  
  /// Set to true to use backend API, false to use local storage
  static bool useRemoteApi = false;

  HealthDataRepository(this._prefs, {RemoteHealthDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  RemoteHealthDataSource get _remote => _remoteDataSource ?? RemoteHealthDataSource();

  // ========== User Profile ==========

  Future<UserProfile> getUserProfile() async {
    if (useRemoteApi) {
      try {
        return await _remote.getUserProfile();
      } catch (e) {
        // Fallback to local on error
      }
    }
    
    final jsonStr = _prefs.getString(_userProfileKey);
    if (jsonStr == null) {
      return UserProfile();
    }
    return UserProfile.fromJson(json.decode(jsonStr));
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    if (useRemoteApi) {
      try {
        await _remote.saveUserProfile(profile);
      } catch (e) {
        // Fallback to local on error
      }
    }
    await _prefs.setString(_userProfileKey, json.encode(profile.toJson()));
  }

  // ========== Exercise Records ==========

  Future<List<ExerciseRecord>> getExerciseRecords() async {
    if (useRemoteApi) {
      try {
        return await _remote.getExerciseRecords();
      } catch (e) {
        // Fallback to local on error
      }
    }
    
    final jsonStr = _prefs.getString(_exerciseRecordsKey);
    if (jsonStr == null) {
      return _getMockExerciseRecords();
    }
    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((e) => ExerciseRecord.fromJson(e)).toList();
  }

  Future<void> saveExerciseRecords(List<ExerciseRecord> records) async {
    if (useRemoteApi) {
      // Remote API handles individual records
      return;
    }
    
    final jsonList = records.map((e) => e.toJson()).toList();
    await _prefs.setString(_exerciseRecordsKey, json.encode(jsonList));
  }

  Future<void> addExerciseRecord(ExerciseRecord record) async {
    if (useRemoteApi) {
      try {
        await _remote.addExerciseRecord(record);
        return;
      } catch (e) {
        // Fallback to local on error
      }
    }
    
    final records = await getExerciseRecords();
    records.insert(0, record);
    await saveExerciseRecords(records);
  }

  // ========== Diet Records ==========

  Future<List<DietRecord>> getDietRecords() async {
    if (useRemoteApi) {
      try {
        return await _remote.getDietRecords();
      } catch (e) {
        // Fallback to local on error
      }
    }
    
    final jsonStr = _prefs.getString(_dietRecordsKey);
    if (jsonStr == null) {
      return _getMockDietRecords();
    }
    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((e) => DietRecord.fromJson(e)).toList();
  }

  Future<void> saveDietRecords(List<DietRecord> records) async {
    if (useRemoteApi) {
      // Remote API handles individual records
      return;
    }
    
    final jsonList = records.map((e) => e.toJson()).toList();
    await _prefs.setString(_dietRecordsKey, json.encode(jsonList));
  }

  Future<void> addDietRecord(DietRecord record) async {
    if (useRemoteApi) {
      try {
        await _remote.addDietRecord(record);
        return;
      } catch (e) {
        // Fallback to local on error
      }
    }
    
    final records = await getDietRecords();
    records.insert(0, record);
    await saveDietRecords(records);
  }

  // ========== Statistics ==========

  Future<DailyStats> getDailyStats(DateTime date) async {
    if (useRemoteApi) {
      try {
        return await _remote.getDailyStats(date);
      } catch (e) {
        // Fallback to local calculation
      }
    }
    
    final exerciseRecords = await getExerciseRecords();
    final dietRecords = await getDietRecords();

    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final dayExercises = exerciseRecords.where((r) =>
        r.timestamp.isAfter(dayStart) && r.timestamp.isBefore(dayEnd)).toList();

    final dayDiets = dietRecords.where((r) =>
        r.timestamp.isAfter(dayStart) && r.timestamp.isBefore(dayEnd)).toList();

    int totalBurn = dayExercises.fold(0, (sum, r) => sum + r.calories);
    int totalIntake = dayDiets.fold(0, (sum, r) => sum + r.nutrients.calories);
    int totalMinutes = dayExercises.fold(0, (sum, r) => sum + r.duration);

    return DailyStats(
      date: date,
      intakeCalories: totalIntake,
      burnCalories: totalBurn,
      exerciseMinutes: totalMinutes,
    );
  }

  Future<List<DailyStats>> getWeeklyStats() async {
    if (useRemoteApi) {
      try {
        return await _remote.getWeeklyStats();
      } catch (e) {
        // Fallback to local calculation
      }
    }
    
    final List<DailyStats> stats = [];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      stats.add(await getDailyStats(date));
    }
    return stats;
  }

  Future<List<DailyStats>> getMonthlyStats() async {
    if (useRemoteApi) {
      try {
        return await _remote.getMonthlyStats();
      } catch (e) {
        // Fallback to local calculation
      }
    }
    
    final List<DailyStats> stats = [];
    final now = DateTime.now();
    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      stats.add(await getDailyStats(date));
    }
    return stats;
  }

  Future<Map<ExerciseType, int>> getExerciseTypeDistribution() async {
    if (useRemoteApi) {
      try {
        return await _remote.getExerciseTypeDistribution();
      } catch (e) {
        // Fallback to local calculation
      }
    }
    
    final exerciseRecords = await getExerciseRecords();
    final Map<ExerciseType, int> distribution = {};

    for (var record in exerciseRecords) {
      distribution[record.type] = (distribution[record.type] ?? 0) + record.duration;
    }

    return distribution;
  }

  Future<Nutrients> getTotalNutrients() async {
    if (useRemoteApi) {
      try {
        return await _remote.getTotalNutrients();
      } catch (e) {
        // Fallback to local calculation
      }
    }
    
    final dietRecords = await getDietRecords();

    int totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;

    for (var record in dietRecords) {
      totalCalories += record.nutrients.calories;
      totalProtein += record.nutrients.protein;
      totalCarbs += record.nutrients.carbs;
      totalFat += record.nutrients.fat;
    }

    return Nutrients(
      calories: totalCalories,
      protein: totalProtein,
      carbs: totalCarbs,
      fat: totalFat,
    );
  }

  // ========== Mock Data (Local only) ==========

  List<ExerciseRecord> _getMockExerciseRecords() {
    final now = DateTime.now();
    return [
      ExerciseRecord(
        id: '1',
        type: ExerciseType.running,
        duration: 30,
        intensity: ExerciseIntensity.medium,
        calories: 300,
        timestamp: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      ExerciseRecord(
        id: '2',
        type: ExerciseType.swimming,
        duration: 45,
        intensity: ExerciseIntensity.high,
        calories: 450,
        timestamp: now.subtract(const Duration(days: 2, hours: 5)),
      ),
      ExerciseRecord(
        id: '3',
        type: ExerciseType.fitness,
        duration: 60,
        intensity: ExerciseIntensity.medium,
        calories: 400,
        timestamp: now.subtract(const Duration(days: 3, hours: 3)),
      ),
      ExerciseRecord(
        id: '4',
        type: ExerciseType.cycling,
        duration: 40,
        intensity: ExerciseIntensity.low,
        calories: 250,
        timestamp: now.subtract(const Duration(days: 4, hours: 6)),
      ),
      ExerciseRecord(
        id: '5',
        type: ExerciseType.yoga,
        duration: 30,
        intensity: ExerciseIntensity.low,
        calories: 150,
        timestamp: now.subtract(const Duration(days: 5, hours: 8)),
      ),
    ];
  }

  List<DietRecord> _getMockDietRecords() {
    final now = DateTime.now();
    return [
      DietRecord(
        id: '1',
        mealType: MealType.breakfast,
        foodName: '全麦面包',
        portion: 100,
        nutrients: Nutrients(calories: 250, protein: 8, carbs: 45, fat: 3),
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      DietRecord(
        id: '2',
        mealType: MealType.lunch,
        foodName: '鸡胸肉沙拉',
        portion: 200,
        nutrients: Nutrients(calories: 350, protein: 35, carbs: 15, fat: 12),
        timestamp: now.subtract(const Duration(hours: 6)),
      ),
      DietRecord(
        id: '3',
        mealType: MealType.dinner,
        foodName: '三文鱼蔬菜',
        portion: 180,
        nutrients: Nutrients(calories: 400, protein: 30, carbs: 20, fat: 18),
        timestamp: now.subtract(const Duration(hours: 12)),
      ),
      DietRecord(
        id: '4',
        mealType: MealType.snack,
        foodName: '坚果',
        portion: 30,
        nutrients: Nutrients(calories: 180, protein: 5, carbs: 6, fat: 16),
        timestamp: now.subtract(const Duration(hours: 9)),
      ),
    ];
  }
}

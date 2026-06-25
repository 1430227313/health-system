import 'package:flutter/foundation.dart';
import '../../data/models/models.dart';
import '../../data/mock/health_data_repository.dart';
import 'auth_provider.dart';

enum TrendPeriod { week, month }

class DashboardProvider extends ChangeNotifier {
  final HealthDataRepository _repository;
  AuthProvider? _authProvider;
  bool _authProviderSet = false;
  DailyStats _todayStats = DailyStats(date: DateTime.now());
  List<DailyStats> _weeklyStats = [];
  List<DailyStats> _monthlyStats = [];
  Map<ExerciseType, int> _exerciseDistribution = {};
  Nutrients _nutrientDistribution = Nutrients();
  TrendPeriod _currentPeriod = TrendPeriod.week;

  DashboardProvider(this._repository) {
    _init();
  }

  /// Set auth provider to reload data from API when user logs in
  void setAuthProvider(AuthProvider authProvider) {
    if (_authProviderSet) {
      if (authProvider.isAuthenticated) {
        refresh();
      }
      return;
    }
    
    _authProvider = authProvider;
    _authProvider!.addListener(_onAuthStateChanged);
    _authProviderSet = true;
    
    if (authProvider.isAuthenticated) {
      refresh();
    }
  }

  void _onAuthStateChanged() {
    if (_authProvider != null && _authProvider!.isAuthenticated) {
      refresh();
    }
  }

  @override
  void dispose() {
    if (_authProvider != null) {
      _authProvider!.removeListener(_onAuthStateChanged);
    }
    super.dispose();
  }

  Future<void> _init() async {
    await refresh();
  }

  DailyStats get todayStats => _todayStats;
  List<DailyStats> get weeklyStats => _weeklyStats;
  List<DailyStats> get monthlyStats => _monthlyStats;
  List<DailyStats> get currentStats =>
      _currentPeriod == TrendPeriod.week ? _weeklyStats : _monthlyStats;
  Map<ExerciseType, int> get exerciseDistribution => _exerciseDistribution;
  Nutrients get nutrientDistribution => _nutrientDistribution;
  TrendPeriod get currentPeriod => _currentPeriod;

  int get todayIntake => _todayStats.intakeCalories;
  int get todayBurn => _todayStats.burnCalories;
  int get weeklyExerciseMinutes {
    return _weeklyStats.fold(0, (sum, s) => sum + s.exerciseMinutes);
  }

  void setTrendPeriod(TrendPeriod period) {
    _currentPeriod = period;
    notifyListeners();
  }

  Future<void> refresh() async {
    _todayStats = await _repository.getDailyStats(DateTime.now());
    _weeklyStats = await _repository.getWeeklyStats();
    _monthlyStats = await _repository.getMonthlyStats();
    _exerciseDistribution = await _repository.getExerciseTypeDistribution();
    _nutrientDistribution = await _repository.getTotalNutrients();
    notifyListeners();
  }
}

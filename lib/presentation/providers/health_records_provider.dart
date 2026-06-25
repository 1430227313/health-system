import 'package:flutter/foundation.dart';
import '../../data/models/models.dart';
import '../../data/mock/health_data_repository.dart';
import 'auth_provider.dart';

enum RecordFilter { all, exercise, diet }

class HealthRecordsProvider extends ChangeNotifier {
  final HealthDataRepository _repository;
  AuthProvider? _authProvider;
  bool _authProviderSet = false;
  List<ExerciseRecord> _exerciseRecords = [];
  List<DietRecord> _dietRecords = [];
  RecordFilter _currentFilter = RecordFilter.all;

  HealthRecordsProvider(this._repository) {
    _loadRecords();
  }

  /// Set auth provider to reload data from API when user logs in
  void setAuthProvider(AuthProvider authProvider) {
    if (_authProviderSet) {
      if (authProvider.isAuthenticated) {
        _loadRecords();
      }
      return;
    }
    
    _authProvider = authProvider;
    _authProvider!.addListener(_onAuthStateChanged);
    _authProviderSet = true;
    
    if (authProvider.isAuthenticated) {
      _loadRecords();
    }
  }

  void _onAuthStateChanged() {
    if (_authProvider != null && _authProvider!.isAuthenticated) {
      _loadRecords();
    }
  }

  @override
  void dispose() {
    if (_authProvider != null) {
      _authProvider!.removeListener(_onAuthStateChanged);
    }
    super.dispose();
  }

  List<ExerciseRecord> get exerciseRecords => _exerciseRecords;
  List<DietRecord> get dietRecords => _dietRecords;
  RecordFilter get currentFilter => _currentFilter;

  List<dynamic> get allRecords {
    final List<dynamic> all = [..._exerciseRecords, ..._dietRecords];
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all;
  }

  List<dynamic> get filteredRecords {
    switch (_currentFilter) {
      case RecordFilter.all:
        return allRecords;
      case RecordFilter.exercise:
        return _exerciseRecords;
      case RecordFilter.diet:
        return _dietRecords;
    }
  }

  Future<void> _loadRecords() async {
    _exerciseRecords = await _repository.getExerciseRecords();
    _dietRecords = await _repository.getDietRecords();
    notifyListeners();
  }

  void setFilter(RecordFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  Future<void> addExerciseRecord(ExerciseRecord record) async {
    await _repository.addExerciseRecord(record);
    _loadRecords();
  }

  Future<void> addDietRecord(DietRecord record) async {
    await _repository.addDietRecord(record);
    _loadRecords();
  }

  Future<void> refresh() async {
    await _loadRecords();
  }
}

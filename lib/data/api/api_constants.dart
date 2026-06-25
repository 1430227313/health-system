class ApiConstants {
  static const String defaultBaseUrl = 'http://localhost:8080/api/v1';

  @Deprecated('Use ServerConfig or ApiClient.baseUrl instead')
  static const String baseUrl = defaultBaseUrl;

  // Auth endpoints
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authRefresh = '/auth/refresh';
  static const String authPassword = '/auth/password';

  // User Profile endpoints
  static const String userProfile = '/user/profile';
  static const String userProfileSave = '/user/profile/save';

  // Exercise Records endpoints
  static const String exerciseRecords = '/exercise/records';
  static const String exerciseRecordCreate = '/exercise/records/create';
  static String exerciseRecordUpdate(String id) => '/exercise/records/$id/update';
  static String exerciseRecordDelete(String id) => '/exercise/records/$id/delete';

  // Diet Records endpoints
  static const String dietRecords = '/diet/records';
  static const String dietRecordCreate = '/diet/records/create';
  static String dietRecordUpdate(String id) => '/diet/records/$id/update';
  static String dietRecordDelete(String id) => '/diet/records/$id/delete';

  // Statistics endpoints
  static const String dailyStats = '/stats/daily';
  static const String weeklyStats = '/stats/weekly';
  static const String monthlyStats = '/stats/monthly';
  static const String exerciseDistribution = '/stats/exercise/distribution';
  static const String nutrientSummary = '/stats/nutrient/summary';
}

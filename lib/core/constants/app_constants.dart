class AppConstants {
  AppConstants._();

  static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

  // Durasi timeout
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Key SharedPreferences untuk cache task
  static const String cachedTasksKey = 'cached_tasks';
}

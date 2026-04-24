// lib/config/constants.dart
class AppConstants {
  // API Constants
  static const int apiTimeout = 30000;
  static const int maxRetries = 300;
  static const int pageSize = 20;

  // Database Constants
  static const int databaseVersion = 1;
  static const String databaseName = 'ukulima_offline.db';

  // Sync Constants
  static const int syncBatchSize = 50;
  static const Duration syncInterval = Duration(minutes: 15);
  static const Duration syncTimeout = Duration(minutes: 5);

  // Validation Constants
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const String phoneRegex = r'^\+?[0-9]{10,15}$';
  static const String emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

  // Storage Keys
  static const String keyUser = 'current_user';
  static const String keyToken = 'auth_token';
  static const String keyDeviceId = 'device_id';
  static const String keyTheme = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyLastSync = 'last_sync';
  static const String keySettings = 'app_settings';

  // Default Values
  static const double defaultDeductionPercentage = 30.0;
  static const String defaultCurrency = 'TZS';
  static const String defaultLanguage = 'en';

  // Animation Durations
  static const Duration pageTransition = Duration(milliseconds: 300);
  static const Duration cardAnimation = Duration(milliseconds: 200);
  static const Duration snackbarDuration = Duration(seconds: 3);

  // Role Constants
  static const List<String> adminRoles = ['admin', 'developer', 'IT'];
  static const List<String> buyerRoles = ['buyer', 'clerk', 'admin', 'IT'];
  static const List<String> officerRoles = ['officer', 'admin', 'IT'];
  static const List<String> managerRoles = ['manager', 'admin', 'IT'];
}
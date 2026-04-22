// lib/config/app_config.dart
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukulima_mobile_v1/core/database/app_database.dart';
import 'package:uuid/uuid.dart';
// import 'app_config.dart';

class AppConfig {
  static const bool isRelease = bool.fromEnvironment('dart.vm.product');

  static const String appName = 'Ukulima ERP';
  static const String version = '1.0.0';

  // API Configuration
  static const String baseUrl = 'http://192.168.1.152:5000/api';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Database Configuration
  static const String databaseName = 'ukulima_offline.db';
  static const String DB_PATH = 'DB_PATH';
  static const int databaseVersion = 1;

  // Sync Configuration
  static const int syncBatchSize = 100;
  static const int maxRetryAttempts = 3;
  static const Duration syncInterval = Duration(minutes: 30);

  // Device Configuration
  static String deviceId = '';
  static const String deviceIdKey = 'device_id';
}


class DeviceService {
  static Future<void> initDeviceId() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if already saved
    String? savedId = prefs.getString(AppConfig.deviceIdKey);

    if (savedId != null && savedId.isNotEmpty) {
      AppConfig.deviceId = savedId;
      return;
    }

    final deviceInfo = DeviceInfoPlugin();
    String deviceId;

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id; // NOT always reliable alone
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor ?? const Uuid().v4();
    } else {
      deviceId = const Uuid().v4();
    }

    // Fallback safety (important)
    if (deviceId.isEmpty) {
      deviceId = const Uuid().v4();
    }

    await prefs.setString(AppConfig.deviceIdKey, deviceId);
    AppConfig.deviceId = deviceId;
  }
}
// lib/core/utils/device_id.dart
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../../config/constants.dart';

class DeviceId {
  static String _deviceId = '';

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _deviceId = prefs.getString(AppConstants.keyDeviceId) ?? '';

    if (_deviceId.isEmpty) {
      _deviceId = await _generateDeviceId();
      await prefs.setString(AppConstants.keyDeviceId, _deviceId);
    }
  }

  static String get() => _deviceId;

  static Future<String> _generateDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();

    try {
      if (await deviceInfo.androidInfo != null) {
        final androidInfo = await deviceInfo.androidInfo;
        return 'AND-${androidInfo.id.substring(0, 8).toUpperCase()}';
      } else if (await deviceInfo.iosInfo != null) {
        final iosInfo = await deviceInfo.iosInfo;
        return 'IOS-${iosInfo.identifierForVendor?.substring(0, 8).toUpperCase() ?? _generateRandomId()}';
      }
    } catch (e) {
      // Fallback to random ID
    }

    return _generateRandomId();
  }

  static String _generateRandomId() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    final id = List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
    return 'DEV-$id';
  }
}
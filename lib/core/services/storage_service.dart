import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService instance = StorageService._init();

  late SharedPreferences _prefs;
  final _secureStorage = const FlutterSecureStorage();

  StorageService._init();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Secure storage for sensitive data
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: 'auth_token', value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  Future<void> saveCredentials(String email, String password) async {
    await _secureStorage.write(key: 'offline_email', value: email);
    await _secureStorage.write(key: 'offline_password', value: password);
  }

  Future<Map<String, String?>> getCredentials() async {
    final email = await _secureStorage.read(key: 'offline_email');
    final password = await _secureStorage.read(key: 'offline_password');
    return {'email': email, 'password': password};
  }

  Future<void> clearCredentials() async {
    await _secureStorage.delete(key: 'offline_email');
    await _secureStorage.delete(key: 'offline_password');
    await _secureStorage.delete(key: 'auth_token');
  }

  // Regular storage for non-sensitive data
  Future<void> saveUser(Map<String, dynamic> user) async {
    await _prefs.setString('user_id', user['id']);
    await _prefs.setString('user_name', '${user['firstName']} ${user['lastName']}');
    await _prefs.setString('user_role', user['role']);
    await _prefs.setString('user_code', user['code']);
    await _prefs.setString('user_location_id', user['locationId']);
    if (user['warehouseId'] != null) {
      await _prefs.setString('user_warehouse_id', user['warehouseId']);
    }
  }

  String? getUserId() => _prefs.getString('user_id');
  String? getUserName() => _prefs.getString('user_name');
  String? getUserRole() => _prefs.getString('user_role');
  String? getUserCode() => _prefs.getString('user_code');
  String? getUserLocationId() => _prefs.getString('user_location_id');
  String? getUserWarehouseId() => _prefs.getString('user_warehouse_id');

  Map<String, dynamic>? getUser() {
    final userId = getUserId();
    final userName = getUserName();
    final userRole = getUserRole();
    final userCode = getUserCode();
    final userLocationId = getUserLocationId();
    final userWarehouseId = getUserWarehouseId();

    if (userId == null || userName == null || userRole == null || userCode == null || userLocationId == null) {
      return null;
    }

    // Parse name into firstName and lastName
    final nameParts = userName.split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts[0] : '';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    return {
      'id': userId,
      'firstName': firstName,
      'lastName': lastName,
      'role': userRole,
      'code': userCode,
      'locationId': userLocationId,
      'warehouseId': userWarehouseId,
    };
  }

  Future<void> saveLastSyncTime(DateTime time) async {
    await _prefs.setString('last_sync_time', time.toIso8601String());
  }

  DateTime? getLastSyncTime() {
    final timeStr = _prefs.getString('last_sync_time');
    return timeStr != null ? DateTime.parse(timeStr) : null;
  }

  Future<void> clearAll() async {
    await _prefs.clear();
    await _secureStorage.deleteAll();
  }
}

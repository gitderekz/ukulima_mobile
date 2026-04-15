import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../constants/api_constants.dart';
import 'storage_service.dart';
import '../database/database_helper.dart';
import '../utils/logger.dart';

class AuthService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  Future<Map<String, dynamic>> login(String email, String password) async {
    print('EMAIL: ${email}');
    try {
      // Check internet connectivity
      final connectivityResult = await Connectivity().checkConnectivity();
      final hasInternet = connectivityResult != ConnectivityResult.none;

      if (hasInternet) {
        // Online login
        final response = await _dio.post(
          ApiConstants.loginEndpoint,
          data: {'email': email, 'password': password},
        );

        if (response.statusCode == 200) {
          final data = response.data['data'];
          print('RESPONSE: ${response.data}');

          // Save credentials for offline use
          await StorageService.instance.saveCredentials(email, password);
          await StorageService.instance.saveToken(data['token']);
          await StorageService.instance.saveUser(data['user']);

          AppLogger.info('Online login successful');
          return {'success': true, 'user': data['user']};
        }else{
          print('RESPONSE X: ${response.data}');
        }
      } else {
        // Offline login
        final savedCreds = await StorageService.instance.getCredentials();

        if (savedCreds['email'] == email && savedCreds['password'] == password) {
          final userId = StorageService.instance.getUserId();

          // Get user from local database
          final db = await DatabaseHelper.instance.database;
          final users = await db.query(
            'users',
            where: 'id = ?',
            whereArgs: [userId],
          );

          if (users.isNotEmpty) {
            AppLogger.info('Offline login successful');
            return {'success': true, 'user': users.first};
          }
        }

        return {
          'success': false,
          'message': 'Invalid offline credentials or no cached data',
        };
      }

      return {'success': false, 'message': 'Login failed'};
    } catch (e) {
      AppLogger.error('Login error: $e');

      // Try offline login on error
      final savedCreds = await StorageService.instance.getCredentials();
      if (savedCreds['email'] == email && savedCreds['password'] == password) {
        return {'success': true, 'user': {'email': email}};
      }

      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> logout() async {
    await StorageService.instance.clearAll();
    await DatabaseHelper.instance.clearAll();
    AppLogger.info('Logout successful');
  }
}

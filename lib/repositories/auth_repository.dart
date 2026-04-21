// lib/repositories/auth_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../core/database/app_database.dart';
import '../models/user.dart';
import '../config/constants.dart';
import '../core/utils/logger.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();
  final AppDatabase _database = AppDatabase();

  Future<User?> login(String email, String password) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        {'email': email, 'password': password},
      );
      print('Login response: $response');
      print("Rsuccess: ${response['success']}");

      if (response['success'] == true) {
        final data = response['data'];
        final token = data['token'] as String;
        final user = User.fromJson(data['user'] as Map<String, dynamic>);

        // Save token
        await _apiClient.setAuthToken(token);

        // Save user to local database
        await _saveUserLocally(user, password);

        // Save to shared preferences for offline login
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyUser, jsonEncode(user.toJson()));
        await prefs.setString(AppConstants.keyToken, token);

        Logger.info('User logged in: ${user.email}');
        return user;
      }

      throw Exception(response['message'] ?? 'Login failed');
    } catch (e) {
      Logger.error('Login error', e);
      rethrow;
    }
  }

  Future<User?> offlineLogin(String email, String password) async {
    try {
      final db = await _database.database;

      final result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (result.isNotEmpty) {
        final user = User.fromJson(result.first);

        // Mark as logged in
        await db.update(
          'users',
          {'isLoggedIn': 1},
          where: 'id = ?',
          whereArgs: [user.id],
        );

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyUser, jsonEncode(user.toJson()));

        Logger.info('Offline login successful: ${user.email}');
        return user;
      }

      return null;
    } catch (e) {
      Logger.error('Offline login error', e);
      return null;
    }
  }

  Future<void> _saveUserLocally(User user, String password) async {
    final db = await _database.database;

    final userData = user.toJson();
    userData['password'] = password;
    userData['isLoggedIn'] = 1;

    await db.insert(
      'users',
      userData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> logout() async {
    _apiClient.clearAuthToken();

    final db = await _database.database;
    await db.update('users', {'isLoggedIn': 0});

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyUser);

    Logger.info('User logged out');
  }

  Future<User?> getCurrentUser() async {
    try {
      final db = await _database.database;

      final result = await db.query(
        'users',
        where: 'isLoggedIn = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first);
      }

      return null;
    } catch (e) {
      Logger.error('Get current user error', e);
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }
}
// lib/providers/auth_provider.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukulima_mobile_v1/config/constants.dart';
import 'package:ukulima_mobile_v1/core/utils/error_handler.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';
import '../core/utils/logger.dart';
import '../core/network/api_endpoints.dart';
import '../core/network/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final ApiClient _apiClient = ApiClient();

  User? _currentUser;
  bool _isLoading = false;
  bool _isOfflineMode = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isOfflineMode => _isOfflineMode;
  bool get isAuthenticated => _currentUser != null;
  String? get error => _error;

  bool get isAdmin => _currentUser?.role == 'admin' || _currentUser?.role == 'developer';
  bool get isDeveloper => _currentUser?.role == 'developer';
  bool get isBuyer => AppConstants.buyerRoles.contains(_currentUser?.role);
  bool get isOfficer => AppConstants.officerRoles.contains(_currentUser?.role);

  AuthProvider() {
    _loadCurrentUser();
  }

  // Future<void> _loadCurrentUser() async {
  //   try {
  //     _currentUser = await _authRepository.getCurrentUser();
  //     _isOfflineMode = _currentUser != null;
  //     notifyListeners();
  //   } catch (e) {
  //     Logger.error('Load current user error', e);
  //   }
  // }
  Future<void> _loadCurrentUser() async {
    try {
      // First try to get from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(AppConstants.keyUser);

      if (userJson != null) {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        _currentUser = User.fromJson(userMap);

        // Also check if user is logged in locally
        final dbUser = await _authRepository.getCurrentUser();
        if (dbUser != null) {
          _currentUser = dbUser;
          _isOfflineMode = true;
        }

        notifyListeners();
        Logger.info('User loaded from storage: ${_currentUser?.email}');
      } else {
        // Check local database
        final dbUser = await _authRepository.getCurrentUser();
        if (dbUser != null) {
          _currentUser = dbUser;
          _isOfflineMode = true;
          notifyListeners();
          Logger.info('User loaded from database: ${_currentUser?.email}');
        }
      }
    } catch (e) {
      Logger.error('Load current user error', e);
      ErrorHandler.logError(e, null, screen: 'AuthProvider', action: 'loadCurrentUser');
    }
  }

// Add token validation method
  Future<bool> validateStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyToken);

    if (token == null) return false;

    try {
      // Try to validate with server
      final response = await _apiClient.get(ApiEndpoints.me);
      return response['success'] == true;
    } catch (e) {
      // If offline, check local user
      final localUser = await _authRepository.getCurrentUser();
      return localUser != null;
    }
  }


  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;

    try {
      // Try online login first
      User? user;

      try {
        user = await _authRepository.login(email, password);
        print('User: logged');
        _isOfflineMode = false;
      } catch (e) {
        // Try offline login
        Logger.info('Online login failed, trying offline...');
        user = await _authRepository.offlineLogin(email, password);
        _isOfflineMode = user != null;
      }

      if (user != null) {
        print('User: ${user.email}, Role: ${user.role}, Offline: $_isOfflineMode');
        _currentUser = user;
        notifyListeners();
        return true;
      }

      _error = 'Invalid credentials';
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);

    try {
      await _authRepository.logout();
      _currentUser = null;
      _isOfflineMode = false;
      notifyListeners();
    } catch (e) {
      Logger.error('Logout error', e);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
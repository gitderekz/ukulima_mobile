// lib/core/network/api_client.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/app_config.dart';
import '../../config/constants.dart';
import '../utils/logger.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  // late http.Client _client;
  // String? _authToken;

  factory ApiClient() => _instance;
  ApiClient._internal() {
    _client = http.Client();
  }
  late http.Client _client;
  String? _authToken;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await _loadToken();
    _initialized = true;
  }

  // ApiClient() {
  //   print('Initializing ApiClient');
  //   _client = http.Client();
  //   // _loadToken();
  //   print('ApiClient initialized with token: $_authToken');
  // }

  // Future<void> init() async {
  //   await _loadToken();
  // }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString(AppConstants.keyToken);
  }

  Future<void> setAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyToken, token);
  }

  void clearAuthToken() {
    _authToken = null;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    return headers;
  }

  Future<Map<String, dynamic>> get(
      String endpoint, {
        Map<String, String>? queryParams,
      }) async {
    return _request(
      'GET',
      endpoint,
      queryParams: queryParams,
    );
  }

  Future<Map<String, dynamic>> post(
      String endpoint,
      Map<String, dynamic>? body,
      ) async {
    print('Login endpoint: ${endpoint}');
    return _request(
      'POST',
      endpoint,
      body: body,
    );
  }

  // Future<Map<String, dynamic>> post(
  //     String endpoint,
  //     Map<String, dynamic>? map,
  //     {
  //       Map<String, dynamic>? body,
  //     }
  //     ) async {
  //   return _request(
  //     'POST',
  //     endpoint,
  //     body: body ?? map,
  //   );
  // }

  Future<Map<String, dynamic>> put(
      String endpoint, {
        Map<String, dynamic>? body,
      }) async {
    return _request(
      'PUT',
      endpoint,
      body: body,
    );
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    return _request('DELETE', endpoint);
  }

  Future<Map<String, dynamic>> _request(
      String method,
      String endpoint, {
        Map<String, String>? queryParams,
        Map<String, dynamic>? body,
      }) async {
    var uri = Uri.parse('${AppConfig.baseUrl}$endpoint');

    if (queryParams != null) {
      uri = uri.replace(queryParameters: queryParams);
    }

    Logger.info('$method ${uri.path}');

    try {
      http.Response response;

      switch (method) {
        case 'GET':
          response = await _client.get(
            uri,
            headers: _headers,
          ).timeout(const Duration(milliseconds: AppConstants.apiTimeout));
          break;
        case 'POST':
          response = await _client.post(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(const Duration(milliseconds: AppConstants.apiTimeout));
          break;
        case 'PUT':
          response = await _client.put(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(const Duration(milliseconds: AppConstants.apiTimeout));
          break;
        case 'DELETE':
          response = await _client.delete(
            uri,
            headers: _headers,
          ).timeout(const Duration(milliseconds: AppConstants.apiTimeout));
          break;
        default:
          throw Exception('Unsupported method: $method');
      }

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } on HttpException {
      throw Exception('HTTP error occurred');
    } on FormatException {
      throw Exception('Invalid response format');
    } catch (e) {
      Logger.error('API Error: $e');
      throw Exception('Network error: ${e.toString()}');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final body = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: Please login again');
    } else if (response.statusCode == 403) {
      throw Exception('Forbidden: Insufficient permissions');
    } else if (response.statusCode == 404) {
      throw Exception('Resource not found');
    } else if (response.statusCode >= 500) {
      throw Exception('Server error: Please try again later');
    } else {
      throw Exception(body['message'] ?? 'Request failed');
    }
  }

  void dispose() {
    _client.close();
  }
}
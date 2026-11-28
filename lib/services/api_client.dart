import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

/// Custom exception for API errors with structured server messages.
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final bool isConflict;
  final Map<String, dynamic>? rawErrors;

  ApiException({
    required this.statusCode,
    required this.message,
    this.isConflict = false,
    this.rawErrors,
  });

  @override
  String toString() => message;
}

/// Central HTTP Client with JWT/Token management and automatic header injection.
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  static const String _keyAccessToken = 'auth_access_token';
  static const String _keyRefreshToken = 'auth_refresh_token';
  static const String _keyDrfToken = 'auth_drf_token';
  static const String _keyUserData = 'auth_user_data';

  String? _accessToken;
  String? _refreshToken;
  String? _drfToken;

  /// Initializes tokens from persistent storage
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString(_keyAccessToken);
    _refreshToken = prefs.getString(_keyRefreshToken);
    _drfToken = prefs.getString(_keyDrfToken);
  }

  bool get isAuthenticated => _accessToken != null && _accessToken!.isNotEmpty;

  String? get currentAccessToken => _accessToken;
  String? get currentRefreshToken => _refreshToken;
  String? get currentDrfToken => _drfToken;

  /// Saves login session credentials
  Future<void> saveSession({
    required String access,
    required String refresh,
    required String token,
    required Map<String, dynamic> userJson,
  }) async {
    _accessToken = access;
    _refreshToken = refresh;
    _drfToken = token;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAccessToken, access);
    await prefs.setString(_keyRefreshToken, refresh);
    await prefs.setString(_keyDrfToken, token);
    await prefs.setString(_keyUserData, jsonEncode(userJson));
  }

  /// Retrieves saved cached user JSON if any
  Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUserData);
    if (raw != null && raw.isNotEmpty) {
      try {
        return jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {}
    }
    return null;
  }

  /// Clears session and local storage
  Future<void> clearSession() async {
    _accessToken = null;
    _refreshToken = null;
    _drfToken = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyRefreshToken);
    await prefs.remove(_keyDrfToken);
    await prefs.remove(_keyUserData);
  }

  Map<String, String> _buildHeaders({bool includeAuth = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      if (_accessToken != null && _accessToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer $_accessToken';
      } else if (_drfToken != null && _drfToken!.isNotEmpty) {
        headers['Authorization'] = 'Token $_drfToken';
      }
    }
    return headers;
  }

  /// GET request
  Future<dynamic> get(String url, {bool requiresAuth = true}) async {
    try {
      final uri = Uri.parse(url);
      final response = await http.get(uri, headers: _buildHeaders(includeAuth: requiresAuth));
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        statusCode: 0,
        message: 'Unable to connect to server at ${ApiConfig.baseUrl}. Please check your connection or IP setting.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(statusCode: 500, message: e.toString());
    }
  }

  /// POST request
  Future<dynamic> post(String url, {Map<String, dynamic>? body, bool requiresAuth = true}) async {
    try {
      final uri = Uri.parse(url);
      final response = await http.post(
        uri,
        headers: _buildHeaders(includeAuth: requiresAuth),
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        statusCode: 0,
        message: 'Unable to connect to server at ${ApiConfig.baseUrl}. Please check your connection or IP setting.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(statusCode: 500, message: e.toString());
    }
  }

  /// PUT request
  Future<dynamic> put(String url, {Map<String, dynamic>? body, bool requiresAuth = true}) async {
    try {
      final uri = Uri.parse(url);
      final response = await http.put(
        uri,
        headers: _buildHeaders(includeAuth: requiresAuth),
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        statusCode: 0,
        message: 'Unable to connect to server at ${ApiConfig.baseUrl}. Please check your connection or IP setting.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(statusCode: 500, message: e.toString());
    }
  }

  /// DELETE request
  Future<dynamic> delete(String url, {bool requiresAuth = true}) async {
    try {
      final uri = Uri.parse(url);
      final response = await http.delete(uri, headers: _buildHeaders(includeAuth: requiresAuth));
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        statusCode: 0,
        message: 'Unable to connect to server at ${ApiConfig.baseUrl}. Please check your connection or IP setting.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(statusCode: 500, message: e.toString());
    }
  }

  dynamic _processResponse(http.Response response) {
    dynamic jsonBody;
    if (response.body.isNotEmpty) {
      try {
        jsonBody = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        jsonBody = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    // Server-side Conflict (HTTP 409) or Validation Error (HTTP 400)
    String errorMsg = 'An unexpected error occurred (${response.statusCode}).';
    bool conflict = response.statusCode == 409;
    Map<String, dynamic>? rawErrors;

    if (jsonBody is Map<String, dynamic>) {
      rawErrors = jsonBody;
      if (jsonBody.containsKey('conflict') && jsonBody['conflict'] == true) {
        conflict = true;
      }
      if (jsonBody.containsKey('detail')) {
        errorMsg = jsonBody['detail'].toString();
      } else if (jsonBody.containsKey('non_field_errors')) {
        final val = jsonBody['non_field_errors'];
        errorMsg = val is List ? val.join(' ') : val.toString();
      } else {
        // Collect first field error
        final firstKey = jsonBody.keys.first;
        final val = jsonBody[firstKey];
        if (val is List) {
          errorMsg = '$firstKey: ${val.join(', ')}';
        } else {
          errorMsg = '$firstKey: $val';
        }
      }
    } else if (jsonBody is String && jsonBody.isNotEmpty) {
      errorMsg = jsonBody;
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: errorMsg,
      isConflict: conflict,
      rawErrors: rawErrors,
    );
  }
}

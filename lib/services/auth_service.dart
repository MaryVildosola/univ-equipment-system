import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  /// Logs in user using their University/Employee ID, saves tokens in storage, and returns the UserModel.
  Future<UserModel> login(String universityId, String password) async {
    final response = await _client.post(
      ApiConfig.loginUrl,
      body: {
        'university_id': universityId.trim(),
        'password': password,
      },
      requiresAuth: false,
    );

    if (response is Map<String, dynamic>) {
      final access = response['access'] as String? ?? '';
      final refresh = response['refresh'] as String? ?? '';
      final token = response['token'] as String? ?? '';
      final userJson = response['user'] as Map<String, dynamic>? ?? {};

      await _client.saveSession(
        access: access,
        refresh: refresh,
        token: token,
        userJson: userJson,
      );

      return UserModel.fromJson(userJson);
    }

    throw ApiException(statusCode: 500, message: 'Invalid response format from login endpoint.');
  }

  /// Retrieves the current authenticated user's profile.
  Future<UserModel> getProfile() async {
    final response = await _client.get(ApiConfig.profileUrl);
    return UserModel.fromJson(response as Map<String, dynamic>);
  }

  /// Logs out the user and cleans up persisted storage.
  Future<void> logout() async {
    try {
      await _client.post(ApiConfig.logoutUrl);
    } catch (_) {
      // Even if network fails, always clear local session
    } finally {
      await _client.clearSession();
    }
  }

  /// Retrieves saved cached user without making a network request.
  Future<UserModel?> getCachedUser() async {
    final json = await _client.getSavedUser();
    if (json != null) {
      return UserModel.fromJson(json);
    }
    return null;
  }
}

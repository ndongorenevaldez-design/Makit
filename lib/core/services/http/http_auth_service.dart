import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../repositories/auth_repository.dart';
import '../../config/app_config.dart';

/// HTTP implementation of [AuthRepository].
///
/// Calls the GlassFish backend at [AppConfig.baseUrl]/auth/*.
/// On successful login/register, stores the JWT token and user info
/// in SharedPreferences for session persistence.
class HttpAuthService implements AuthRepository {
  final String _base = '${AppConfig.baseUrl}/auth';

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Build headers — adds Authorization Bearer token if one is stored.
  Future<Map<String, String>> _headers({bool withAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConfig.jwtTokenKey);
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  /// Parse response body as JSON map.
  Map<String, dynamic> _parseBody(http.Response response) {
    try {
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return {'error': response.body};
    }
  }

  /// Persist auth session locally after successful login/register.
  Future<void> _saveSession(Map<String, dynamic> responseBody) async {
    final prefs = await SharedPreferences.getInstance();
    final token = responseBody['token'] as String?;
    final user  = responseBody['user']  as Map<String, dynamic>?;

    if (token != null) await prefs.setString(AppConfig.jwtTokenKey, token);
    if (user != null) {
      await prefs.setString(AppConfig.userRoleKey,  user['role']  as String? ?? '');
      await prefs.setString(AppConfig.userIdKey,    user['id']    as String? ?? '');
      await prefs.setString(AppConfig.userEmailKey, user['email'] as String? ?? '');
    }
  }

  // ── AuthRepository interface ──────────────────────────────────────────────

  /// POST /auth/login
  /// Returns: { "token": "...", "user": { "id", "email", "role", ... } }
  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http
        .post(
          Uri.parse('$_base/login'),
          headers: await _headers(),
          body: json.encode({'email': email, 'password': password}),
        )
        .timeout(AppConfig.receiveTimeout);

    final body = _parseBody(response);

    if (response.statusCode == 200) {
      await _saveSession(body);
      return body;
    }

    throw Exception(body['error'] ?? 'Login failed (${response.statusCode})');
  }

  /// POST /auth/register
  /// [userData] must contain: fullName, email, password, role.
  /// Optional: phone.
  @override
  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final response = await http
        .post(
          Uri.parse('$_base/register'),
          headers: await _headers(),
          body: json.encode(userData),
        )
        .timeout(AppConfig.receiveTimeout);

    final body = _parseBody(response);

    if (response.statusCode == 201) {
      await _saveSession(body);
      return body;
    }

    throw Exception(body['error'] ?? 'Registration failed (${response.statusCode})');
  }

  /// Clears stored session data (JWT, role, user info).
  /// POST /auth/logout is also called if a token is present.
  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConfig.jwtTokenKey);

    // Notify server (fire-and-forget — don't await, ignore errors)
    if (token != null) {
      http
          .post(
            Uri.parse('$_base/logout'),
            headers: await _headers(withAuth: true),
          )
          .catchError((_) {});
    }

    // Clear local session
    await prefs.remove(AppConfig.jwtTokenKey);
    await prefs.remove(AppConfig.userRoleKey);
    await prefs.remove(AppConfig.userIdKey);
    await prefs.remove(AppConfig.userEmailKey);
  }

  /// GET /auth/me — returns the currently authenticated user's profile.
  /// Returns null if no token is stored or the token is invalid.
  @override
  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConfig.jwtTokenKey);
    if (token == null) return null;

    try {
      final response = await http
          .get(
            Uri.parse('$_base/me'),
            headers: await _headers(withAuth: true),
          )
          .timeout(AppConfig.receiveTimeout);

      if (response.statusCode == 200) {
        return _parseBody(response);
      }

      // Token expired or invalid — clear session
      if (response.statusCode == 401) {
        await logout();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

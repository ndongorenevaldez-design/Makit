import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Sign up user with email, password, and role
  Future<Map<String, dynamic>?> signUp({
    required String email,
    required String password,
    required String role,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return _saveAndReturnMockUser(role, email);
  }

  // Sign in user with email and password
  Future<Map<String, dynamic>?> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    if (email.contains('farmer')) {
      return _saveAndReturnMockUser('farmer', email);
    } else {
      return _saveAndReturnMockUser('customer', email);
    }
  }

  // Send password reset email to user
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  // Sign out currently logged-in user
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_role');
  }

  // Retrieve currently authenticated user (mock)
  Future<Map<String, dynamic>?> get currentUser async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token == null) return null;
    return {
      'id': 'mock-user-123',
      'email': 'mock@makit.com',
      'role': prefs.getString('user_role') ?? 'customer',
    };
  }

  // Fetch the role of a user
  Future<String?> getUserRole(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }

  Future<Map<String, dynamic>> _saveAndReturnMockUser(String role, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', 'mock_jwt_token_12345');
    await prefs.setString('user_role', role);
    return {
      'id': 'mock-user-123',
      'email': email,
      'role': role,
      'name': 'Mock User',
    };
  }
}

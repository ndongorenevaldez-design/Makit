import 'package:shared_preferences/shared_preferences.dart';
import '../../repositories/auth_repository.dart';

class MockAuthService implements AuthRepository {
  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Hardcoded mock user for testing
    if (email == 'farmer@makit.com' && password == 'password') {
      return _saveAndReturnMockUser('farmer');
    } else if (email == 'buyer@makit.com' && password == 'password') {
      return _saveAndReturnMockUser('customer');
    }
    
    throw Exception('Invalid email or password');
  }

  @override
  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    await Future.delayed(const Duration(seconds: 1));
    return _saveAndReturnMockUser(userData['role'] ?? 'customer');
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_role');
  }

  @override
  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token == null) return null;
    
    return {
      'id': 'mock-user-123',
      'email': 'mock@makit.com',
      'role': prefs.getString('user_role') ?? 'customer',
      'name': 'Mock User',
    };
  }

  Future<Map<String, dynamic>> _saveAndReturnMockUser(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', 'mock_jwt_token_12345');
    await prefs.setString('user_role', role);
    return {
      'id': 'mock-user-123',
      'email': '$role@makit.com',
      'role': role,
      'name': 'Mock $role',
    };
  }
}

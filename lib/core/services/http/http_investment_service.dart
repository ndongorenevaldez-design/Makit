import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../repositories/investment_repository.dart';
import '../../config/app_config.dart';

/// HTTP implementation of [InvestmentRepository].
///
/// Calls the GlassFish backend at [AppConfig.baseUrl]/investments/*.
/// Project listing is public; creation requires FARMER JWT; funding requires any JWT.
class HttpInvestmentService implements InvestmentRepository {
  final String _base = '${AppConfig.baseUrl}/investments';

  // ── Helpers ───────────────────────────────────────────────────────────────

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

  Map<String, dynamic> _parseMap(http.Response response) {
    return json.decode(response.body) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> _extractList(http.Response response) {
    final body = json.decode(response.body) as Map<String, dynamic>;
    final list = body['projects'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  void _assertSuccess(http.Response response, [String? context]) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      Map<String, dynamic> body = {};
      try { body = json.decode(response.body) as Map<String, dynamic>; } catch (_) {}
      throw Exception(body['error'] ?? '${context ?? 'Request'} failed (${response.statusCode})');
    }
  }

  // ── InvestmentRepository interface ────────────────────────────────────────

  /// GET /investments → { projects: [...], total: N }
  @override
  Future<List<Map<String, dynamic>>> getProjects() async {
    final response = await http
        .get(Uri.parse(_base), headers: await _headers())
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Get projects');
    return _extractList(response);
  }

  /// GET /investments?farmerId={farmerId}
  @override
  Future<List<Map<String, dynamic>>> getProjectsByFarmer(String farmerId) async {
    final uri = Uri.parse(_base).replace(queryParameters: {'farmerId': farmerId});
    final response = await http
        .get(uri, headers: await _headers())
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Get farmer projects');
    return _extractList(response);
  }

  /// POST /investments — requires FARMER JWT
  /// [project] must have: title, requiredCapital.
  /// Optional: description, expectedRoi, durationMonths.
  @override
  Future<Map<String, dynamic>> createProject(Map<String, dynamic> project) async {
    final response = await http
        .post(
          Uri.parse(_base),
          headers: await _headers(withAuth: true),
          body: json.encode(project),
        )
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Create project');
    return _parseMap(response);
  }

  /// POST /investments/{projectId}/fund — requires any valid JWT
  /// Sends: { "amount": <double> }
  /// Returns the updated investment with new fundedCapital and progressPercent.
  @override
  Future<Map<String, dynamic>> fundProject(String projectId, double amount) async {
    final response = await http
        .post(
          Uri.parse('$_base/$projectId/fund'),
          headers: await _headers(withAuth: true),
          body: json.encode({'amount': amount}),
        )
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Fund project');
    return _parseMap(response);
  }
}

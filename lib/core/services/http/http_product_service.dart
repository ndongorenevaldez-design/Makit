import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../repositories/product_repository.dart';
import '../../config/app_config.dart';

/// HTTP implementation of [ProductRepository].
///
/// Calls the GlassFish backend at [AppConfig.baseUrl]/products/*.
/// All mutating endpoints (create, update, delete) require a valid JWT.
class HttpProductService implements ProductRepository {
  final String _base = '${AppConfig.baseUrl}/products';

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
    final list = body['products'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  void _assertSuccess(http.Response response, [String? context]) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      Map<String, dynamic> body = {};
      try { body = json.decode(response.body) as Map<String, dynamic>; } catch (_) {}
      throw Exception(body['error'] ?? '${context ?? 'Request'} failed (${response.statusCode})');
    }
  }

  // ── ProductRepository interface ───────────────────────────────────────────

  /// GET /products → { products: [...], total: N }
  @override
  Future<List<Map<String, dynamic>>> getProducts() async {
    final response = await http
        .get(Uri.parse(_base), headers: await _headers())
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Get products');
    return _extractList(response);
  }

  /// GET /products?farmerId={farmerId}
  @override
  Future<List<Map<String, dynamic>>> getProductsByFarmer(String farmerId) async {
    final uri = Uri.parse(_base).replace(queryParameters: {'farmerId': farmerId});
    final response = await http
        .get(uri, headers: await _headers())
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Get farmer products');
    return _extractList(response);
  }

  /// POST /products — requires FARMER JWT
  /// [product] must have: name, price, stock. Optional: description, imageUrl.
  @override
  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> product) async {
    final response = await http
        .post(
          Uri.parse(_base),
          headers: await _headers(withAuth: true),
          body: json.encode(product),
        )
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Create product');
    return _parseMap(response);
  }

  /// PUT /products/{id} — requires FARMER JWT (owner only)
  @override
  Future<void> updateProduct(String id, Map<String, dynamic> product) async {
    final response = await http
        .put(
          Uri.parse('$_base/$id'),
          headers: await _headers(withAuth: true),
          body: json.encode(product),
        )
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Update product');
  }

  /// DELETE /products/{id} — requires FARMER JWT (owner only)
  @override
  Future<void> deleteProduct(String id) async {
    final response = await http
        .delete(
          Uri.parse('$_base/$id'),
          headers: await _headers(withAuth: true),
        )
        .timeout(AppConfig.receiveTimeout);
    _assertSuccess(response, 'Delete product');
    // 204 No Content is a success response — no body to parse
  }
}

import '../repositories/auth_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/investment_repository.dart';
import '../services/mock/mock_auth_service.dart';
import '../services/mock/mock_product_service.dart';
import '../services/mock/mock_investment_service.dart';
import '../services/http/http_auth_service.dart';
import '../services/http/http_product_service.dart';
import '../services/http/http_investment_service.dart';
import '../config/app_config.dart';

/// Service locator for Makit repositories.
///
/// Provides either Mock or HTTP implementations based on [AppConfig.useMockServices].
///
/// How to use in screens:
///   final auth = AppServices.auth;
///   final result = await auth.login(email, password);
///
/// To switch to the real GlassFish backend:
///   1. Set `AppConfig.useMockServices = false` in app_config.dart
///   2. Make sure GlassFish is running (see makit-backend/GLASSFISH_SETUP.md)
///   3. Hot-restart the Flutter app
class AppServices {
  AppServices._(); // prevent instantiation

  // ── Lazy singletons ───────────────────────────────────────────────────────

  static AuthRepository? _auth;
  static ProductRepository? _product;
  static InvestmentRepository? _investment;

  /// Auth repository — handles login, register, logout, getCurrentProfile.
  static AuthRepository get auth {
    return _auth ??= AppConfig.useMockServices
        ? MockAuthService()
        : HttpAuthService();
  }

  /// Product repository — handles CRUD for agricultural products.
  static ProductRepository get product {
    return _product ??= AppConfig.useMockServices
        ? MockProductService()
        : HttpProductService();
  }

  /// Investment repository — handles crowdfunding project creation and funding.
  static InvestmentRepository get investment {
    return _investment ??= AppConfig.useMockServices
        ? MockInvestmentService()
        : HttpInvestmentService();
  }

  /// Call this when the user logs out to reset any stateful services.
  /// (Especially important if MockService holds in-memory state.)
  static void reset() {
    _auth = null;
    _product = null;
    _investment = null;
  }
}

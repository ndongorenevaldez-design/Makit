/// Central configuration for the Makit app.
///
/// Switch [useMockServices] between `true` and `false` to toggle between
/// mock services (for UI development) and real GlassFish backend.
///
/// Usage:
///   if (AppConfig.useMockServices) {
///     // wire MockAuthService
///   } else {
///     // wire HttpAuthService
///   }
class AppConfig {
  AppConfig._(); // prevent instantiation

  // ── Service toggle ──────────────────────────────────────────────────────────
  /// Set to `false` when your GlassFish server is running and you want
  /// to test against the real Oracle-backed REST API.
  static const bool useMockServices = true;

  // ── Backend URLs ────────────────────────────────────────────────────────────

  /// Android emulator → host machine localhost.
  /// Change to your LAN IP (e.g., "http://192.168.1.10:8080/api") for
  /// physical device testing, or "http://localhost:8080/api" for web.
  /// Android emulator → host machine localhost.
  /// Change to your LAN IP (e.g., "http://192.168.1.113:8080/makit/api") for
  /// physical device testing on WiFi.
  static const String _androidEmulatorUrl = 'http://10.0.2.2:8080/makit/api';

  /// Web / desktop development (Flutter web or Windows app).
  static const String _localhostUrl = 'http://localhost:8080/makit/api';

  /// Production URL — replace with your server's domain when deployed.
  static const String _productionUrl = 'https://api.makit.com/makit/api';

  /// The effective base URL used by all HTTP services.
  /// Defaults to Android emulator URL for mobile development.
  static const String baseUrl = _androidEmulatorUrl;

  // ── JWT ─────────────────────────────────────────────────────────────────────
  static const String jwtTokenKey    = 'jwt_token';
  static const String userRoleKey    = 'user_role';
  static const String userIdKey      = 'user_id';
  static const String userEmailKey   = 'user_email';

  // ── HTTP timeouts ───────────────────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

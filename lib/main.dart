// Flutter and Firebase core imports
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import auth screens with aliases to avoid name collision
import 'features/auth/screens/login_screen.dart' as login_screen;
import 'features/auth/screens/signup_screen.dart' as signup_screen;

import 'features/auth/screens/reset_password_screen.dart';
import 'features/auth/screens/onboarding_screen.dart';

// Product features
import 'features/products/models/product_model.dart';
import 'features/products/screens/products_screen.dart';
import 'features/products/screens/product_detail_screen.dart';
import 'features/products/screens/add_product_screen.dart';

// Profile features
import 'features/profile/screens/farmer_profile_screen.dart';
import 'features/profile/screens/customer_profile_screen.dart';
import 'features/profile/screens/edit_profile_screen.dart';
import 'features/profile/screens/kyc_screen.dart';

// Investment features
import 'features/investments/models/investment_model.dart';
import 'features/investments/screens/add_investment_screen.dart';
import 'features/investments/screens/investment_detail_screen.dart';

// Notifications and payment features
import 'features/notifications/screens/notifications_screen.dart';
import 'features/payment/payment_screen.dart';

// Firebase web config removed

// AppConfig & Service Locator (Mock ↔ GlassFish toggle)
import 'core/config/app_config.dart';
import 'core/services/app_services.dart';

// ProfileScreenArgs for typed extras
class ProfileScreenArgs {
  final Map<String, dynamic> userProfile;
  ProfileScreenArgs(this.userProfile);
}

// Landing screen after login with profile loading
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});
  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  bool isLoggedIn = false;
  Map<String, dynamic>? userProfile;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadProfile();
  }

  Future<void> _checkAuthAndLoadProfile() async {
    try {
      // Use AppServices.auth instead of direct SharedPreferences access
      final profile = await AppServices.auth.getCurrentProfile();
      
      if (profile == null) {
        setState(() => loading = false);
        return;
      }

      setState(() {
        isLoggedIn = true;
        userProfile = profile;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/login');
      });
      return const SizedBox.shrink();
    }
    if (userProfile == null) {
      return const Scaffold(
          body: Center(child: Text('Failed to load profile')));
    }
    final role = userProfile?['role'] ?? 'customer';
    if (role == 'farmer') {
      return FarmerProfileScreen(userProfile: userProfile!);
    } else if (role == 'customer') {
      return CustomerProfileScreen(userProfile: userProfile!);
    }
    return Scaffold(body: Center(child: Text('Unknown role: $role')));
  }
}

// GoRouter configuration with full routes & redirect
final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    // Root placeholder (redirect handled by redirect callback)
    GoRoute(path: '/', builder: (ctx, state) => const SizedBox.shrink()),

    // Onboarding (first app launch only)
    GoRoute(
        path: '/onboarding', builder: (ctx, state) => const OnboardingScreen()),

    // Authentication routes - use aliases for login and signup screen
    GoRoute(
      path: '/login',
      builder: (ctx, state) => login_screen.LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (ctx, state) => signup_screen.SignupScreen(),
    ),
    GoRoute(
        path: '/reset-password',
        builder: (ctx, state) => const ResetPasswordScreen()),

    // Home (landing) after login
    GoRoute(path: '/home', builder: (ctx, state) => const LandingScreen()),

    // Products
    GoRoute(
      path: '/products',
      builder: (ctx, state) {
        final ownerId = state.uri.queryParameters['ownerId'];
        final currentUserId = state.uri.queryParameters['currentUserId'];
        if (currentUserId == null) {
          return const Scaffold(
              body: Center(child: Text('Current User ID required')));
        }
        return ProductsScreen(ownerId: ownerId, currentUserId: currentUserId);
      },
    ),
    GoRoute(
      path: '/product-detail',
      builder: (ctx, state) {
        final product = state.extra;
        final currentUserId = state.uri.queryParameters['currentUserId'];
        if (product == null || currentUserId == null) {
          return const Scaffold(
              body: Center(child: Text('Product or Current User ID missing')));
        }
        if (product is! Product) {
          return const Scaffold(
              body: Center(child: Text('Invalid product data')));
        }
        return ProductDetailScreen(
            product: product, currentUserId: currentUserId);
      },
    ),
    GoRoute(
      path: '/add-product',
      builder: (ctx, state) {
        final ownerId = state.uri.queryParameters['ownerId'];
        if (ownerId == null) {
          return const Scaffold(body: Center(child: Text('Owner ID required')));
        }
        return AddProductScreen(ownerId: ownerId);
      },
    ),

    // Profile related
    GoRoute(
      path: '/edit-profile',
      builder: (ctx, state) {
        final userProfile = state.extra;
        if (userProfile is Map<String, dynamic>) {
          return EditProfileScreen(userProfile: userProfile);
        }
        return const Scaffold(
            body: Center(child: Text('Profile data missing')));
      },
    ),
    GoRoute(
      path: '/farmer-profile',
      builder: (ctx, state) {
        final args = state.extra;
        if (args is ProfileScreenArgs) {
          return FarmerProfileScreen(userProfile: args.userProfile);
        }
        return const Scaffold(
            body: Center(child: Text('Profile data missing')));
      },
    ),
    GoRoute(
      path: '/customer-profile',
      builder: (ctx, state) {
        final args = state.extra;
        if (args is ProfileScreenArgs) {
          return CustomerProfileScreen(userProfile: args.userProfile);
        }
        return const Scaffold(
            body: Center(child: Text('Profile data missing')));
      },
    ),

    // KYC Screen
    GoRoute(
      path: '/kyc',
      builder: (ctx, state) {
        final userId = state.uri.queryParameters['userId'];
        if (userId == null) {
          return const Scaffold(body: Center(child: Text('User ID required')));
        }
        return KycScreen(userId: userId);
      },
    ),

    // Investment routes
    GoRoute(
      path: '/add-investment',
      builder: (ctx, state) {
        final ownerId = state.uri.queryParameters['ownerId'];
        if (ownerId == null) {
          return const Scaffold(body: Center(child: Text('Owner ID required')));
        }
        return AddInvestmentScreen(farmerId: ownerId);
      },
    ),
    GoRoute(
      path: '/investment-detail',
      builder: (ctx, state) {
        final investment = state.extra;
        final currentUserId = state.uri.queryParameters['currentUserId'];
        if (investment == null || currentUserId == null) {
          return const Scaffold(
              body:
                  Center(child: Text('Investment or Current User ID missing')));
        }
        if (investment is! Investment) {
          return const Scaffold(
              body: Center(child: Text('Invalid investment data')));
        }
        return InvestmentDetailScreen(
            investment: investment, currentUserId: currentUserId);
      },
    ),

    // Notifications
    GoRoute(
        path: '/notifications',
        builder: (ctx, state) => const NotificationsScreen()),

    // Payment
    GoRoute(
      path: '/payment',
      builder: (ctx, state) {
        final args = state.extra;
        if (args == null || args is! Map<String, dynamic>) {
          return const Scaffold(
              body: Center(child: Text('Payment args missing or invalid')));
        }
        return PaymentScreen();
      },
    ),
  ],

  // Redirect based on onboarding & authentication state
  redirect: (context, state) async {
    final prefs = await SharedPreferences.getInstance();
    final hasOnboarded = prefs.getBool('hasOnboarded') ?? false;
    final isLoggedIn = prefs.getString('jwt_token') != null;
    final location = state.uri.path;

    if (!hasOnboarded && location != '/onboarding') {
      return '/onboarding';
    }

    if (hasOnboarded &&
        !isLoggedIn &&
        location != '/login' &&
        location != '/signup' &&
        location != '/reset-password') {
      return '/login';
    }

    if (isLoggedIn && (location == '/login' || location == '/onboarding')) {
      return '/home';
    }
    return null;
  },
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Log service mode for developer visibility
  // ignore: avoid_print
  print('[Makit] Service mode: ${AppConfig.useMockServices ? "MOCK" : "HTTP (GlassFish @ ${AppConfig.baseUrl})"}');

  runApp(const MakitApp());
}

class MakitApp extends StatelessWidget {
  const MakitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      title: 'Makit App',
      theme: ThemeData(primarySwatch: Colors.green),
    );
  }
}

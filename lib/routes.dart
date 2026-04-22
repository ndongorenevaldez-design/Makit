// Essential Flutter and GoRouter imports
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Import models and screens related to products
import 'features/products/models/product_model.dart';
import 'features/products/screens/products_screen.dart';
import 'features/products/screens/product_detail_screen.dart';
import 'features/products/screens/add_product_screen.dart';

// Import profile-related screens and associated classes
import 'features/profile/screens/farmer_profile_screen.dart';
import 'features/profile/screens/customer_profile_screen.dart';
import 'features/profile/screens/edit_profile_screen.dart';
import 'features/profile/screens/kyc_screen.dart';

// Import investment-related models and screens
import 'features/investments/models/investment_model.dart';
import 'features/investments/screens/add_investment_screen.dart';
import 'features/investments/screens/investment_detail_screen.dart';

// Import notification and payment screens
import 'features/notifications/screens/notifications_screen.dart';
import 'features/payment/payment_screen.dart';

// Import main app components, change path according to your project
import 'main.dart'; // Provides LandingScreen, ProfileScreenArgs

// Define GoRouter instance which declares all app routes nicely
final GoRouter router = GoRouter(
  routes: [
    // Landing / home screen at root
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingScreen(),
    ),

    // Product list screen - ownerId and currentUserId query params
    GoRoute(
      path: '/products',
      builder: (context, state) {
        final ownerId = state.uri.queryParameters['ownerId'];
        final currentUserId = state.uri.queryParameters['currentUserId'];
        if (currentUserId == null) {
          return const Scaffold(
            body: Center(child: Text('Current User ID required')),
          );
        }
        return ProductsScreen(ownerId: ownerId, currentUserId: currentUserId);
      },
    ),

    // Product detail screen expects product in extra and currentUserId query param
    GoRoute(
      path: '/product-detail',
      builder: (context, state) {
        final product = state.extra;
        final currentUserId = state.uri.queryParameters['currentUserId'];
        if (product == null || currentUserId == null) {
          return const Scaffold(
            body: Center(child: Text('Product or Current User ID missing')),
          );
        }
        if (product is! Product) {
          return const Scaffold(
            body: Center(child: Text('Invalid product data')),
          );
        }
        return ProductDetailScreen(
            product: product, currentUserId: currentUserId);
      },
    ),

    // Add product screen with ownerId query param
    GoRoute(
      path: '/add-product',
      builder: (context, state) {
        final ownerId = state.uri.queryParameters['ownerId'];
        if (ownerId == null) {
          return const Scaffold(
            body: Center(child: Text('Owner ID required')),
          );
        }
        return AddProductScreen(ownerId: ownerId);
      },
    ),

    // Edit profile screen expects Map<String,dynamic> userProfile as extra
    GoRoute(
      path: '/edit-profile',
      builder: (context, state) {
        final userProfile = state.extra;
        if (userProfile is Map<String, dynamic>) {
          return EditProfileScreen(userProfile: userProfile);
        }
        return const Scaffold(
          body: Center(child: Text('Profile data missing')),
        );
      },
    ),

    // Farmer profile screen expects ProfileScreenArgs as extra
    GoRoute(
      path: '/farmer-profile',
      builder: (context, state) {
        final args = state.extra;
        if (args is ProfileScreenArgs) {
          return FarmerProfileScreen(userProfile: args.userProfile);
        }
        return const Scaffold(
          body: Center(child: Text('Profile data missing')),
        );
      },
    ),

    // Customer profile screen expects ProfileScreenArgs as extra
    GoRoute(
      path: '/customer-profile',
      builder: (context, state) {
        final args = state.extra;
        if (args is ProfileScreenArgs) {
          return CustomerProfileScreen(userProfile: args.userProfile);
        }
        return const Scaffold(
          body: Center(child: Text('Profile data missing')),
        );
      },
    ),

    // KYC screen requires userId query param
    GoRoute(
      path: '/kyc',
      builder: (context, state) {
        final userId = state.uri.queryParameters['userId'];
        if (userId == null) {
          return const Scaffold(
            body: Center(child: Text('User ID required')),
          );
        }
        return KycScreen(userId: userId);
      },
    ),

    // Add investment screen expects ownerId query param (farmerId)
    GoRoute(
      path: '/add-investment',
      builder: (context, state) {
        final ownerId = state.uri.queryParameters['ownerId'];
        if (ownerId == null) {
          return const Scaffold(
            body: Center(child: Text('Owner ID required')),
          );
        }
        return AddInvestmentScreen(farmerId: ownerId);
      },
    ),

    // Investment detail screen requires investment extra and currentUserId query param
    GoRoute(
      path: '/investment-detail',
      builder: (context, state) {
        final investment = state.extra;
        final currentUserId = state.uri.queryParameters['currentUserId'];
        if (investment == null || currentUserId == null) {
          return const Scaffold(
            body: Center(child: Text('Investment or Current User ID missing')),
          );
        }
        if (investment is! Investment) {
          return const Scaffold(
            body: Center(child: Text('Invalid investment data')),
          );
        }
        return InvestmentDetailScreen(
            investment: investment, currentUserId: currentUserId);
      },
    ),

    // Notifications screen
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),

    // Payment screen expects Map<String,dynamic> args as extra
    GoRoute(
      path: '/payment',
      builder: (context, state) {
        final args = state.extra;
        if (args == null || args is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('Payment args missing or invalid')),
          );
        }
        return PaymentScreen();
      },
    ),
  ],
  // Add redirect logic here if you want auth-based navigation control
);

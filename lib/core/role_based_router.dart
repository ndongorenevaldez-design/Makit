import 'package:flutter/material.dart';

// Import your role specific screens
import 'package:makit/features/home/customer_home_screen.dart';
import 'package:makit/features/home/farmer_home_screen.dart';
import 'package:makit/features/home/admin_home_screen.dart';

class RoleBasedRouter {
  static Route<dynamic> generateRoute(RouteSettings settings, String role) {
    switch (role) {
      case 'admin':
        return MaterialPageRoute(builder: (_) => const AdminHomeScreen());
      case 'farmer':
        return MaterialPageRoute(builder: (_) => const FarmerHomeScreen());
      case 'customer':
      default:
        return MaterialPageRoute(builder: (_) => const CustomerHomeScreen());
    }
  }
}

import 'package:flutter/material.dart';
import 'package:makit/core/services/auth_service.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  void _logout(BuildContext context) async {
    await AuthService().signOut();
    // Navigate to login or landing page after logout
    // ignore: use_build_context_synchronously
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navigate to admin settings screen
              Navigator.pushNamed(context, '/admin-settings');
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Implement logout logic
              _logout(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome, Admin!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _buildDashboardCard(
                title: 'Users',
                subtitle: 'Manage all app users',
                icon: Icons.people,
                onTap: () {
                  // Navigate to users management screen
                  Navigator.pushNamed(context, '/admin-users');
                },
              ),
              const SizedBox(height: 12),
              _buildDashboardCard(
                title: 'Farms',
                subtitle: 'Review and manage farms',
                icon: Icons.agriculture,
                onTap: () {
                  // Navigate to farms management screen
                  Navigator.pushNamed(context, '/admin-farms');
                },
              ),
              const SizedBox(height: 12),
              _buildDashboardCard(
                title: 'Investments',
                subtitle: 'Monitor investment products',
                icon: Icons.show_chart,
                onTap: () {
                  // Navigate to investments management screen
                  Navigator.pushNamed(context, '/admin-investments');
                },
              ),
              const SizedBox(height: 12),
              _buildDashboardCard(
                title: 'KYC Requests',
                subtitle: 'Verify user identity requests',
                icon: Icons.verified_user,
                onTap: () {
                  // Navigate to KYC management screen
                  Navigator.pushNamed(context, '/admin-kyc');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      child: ListTile(
        leading: Icon(icon, size: 40, color: Colors.blueAccent),
        title: Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('User Verification (KYC)'),
            leading: const Icon(Icons.verified_user),
            onTap: () =>
                Navigator.pushNamed(context, '/admin/user_verification'),
          ),
          ListTile(
            title: const Text('Platform Analytics'),
            leading: const Icon(Icons.bar_chart),
            onTap: () => Navigator.pushNamed(context, '/admin/stats'),
          ),
        ],
      ),
    );
  }
}

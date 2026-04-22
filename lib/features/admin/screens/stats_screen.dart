import 'package:flutter/material.dart';
import 'package:makit/core/services/adminservice.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final AdminService _adminService = AdminService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Platform Analytics')),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: _adminService.streamPlatformStats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No stats available'));
          }
          final stats = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                title: const Text('Total Users'),
                trailing: Text('${stats['totalUsers'] ?? 0}'),
              ),
              ListTile(
                title: const Text('Total Investments'),
                trailing: Text('${stats['totalInvestments'] ?? 0}'),
              ),
              ListTile(
                title: const Text('Total Transactions'),
                trailing: Text('${stats['totalTransactions'] ?? 0}'),
              ),
              // Add more stats as needed
            ],
          );
        },
      ),
    );
  }
}

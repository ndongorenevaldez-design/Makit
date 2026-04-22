import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makit/core/services/auth_service.dart';
import '../../core/services/profile_service.dart';

class FarmerHomeScreen extends StatefulWidget {
  const FarmerHomeScreen({super.key});

  @override
  State<FarmerHomeScreen> createState() => _FarmerHomeScreenState();
}

class _FarmerHomeScreenState extends State<FarmerHomeScreen> {
  final ProfileService _profileService = ProfileService();

  String? currentFarmerId;

  @override
  void initState() {
    super.initState();
    _initFarmerId();
  }

  Future<void> _initFarmerId() async {
    final user = await AuthService().currentUser;
    if (user != null) {
      if (!mounted) return;
      setState(() {
        currentFarmerId = user['id'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentFarmerId == null) {
      return const Scaffold(
          body: Center(child: Text('Please sign in to view your farms.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Farms')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _profileService.getFarmsByFarmer(currentFarmerId!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No farms found.'));
          }

          final farms = snapshot.data!.docs;

          return ListView.builder(
            itemCount: farms.length,
            itemBuilder: (context, index) {
              final farm = farms[index].data();
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(farm['name'] ?? 'Unnamed Farm'),
                  subtitle: Text(farm['location'] ?? 'No location specified'),
                  trailing:
                      farm['status'] != null ? Text(farm['status']) : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

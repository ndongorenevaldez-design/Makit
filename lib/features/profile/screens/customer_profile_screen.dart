import 'package:flutter/material.dart';
import 'package:makit/core/services/auth_service.dart';
import 'package:makit/core/services/profile_service.dart';

class CustomerProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userProfile;

  const CustomerProfileScreen({super.key, required this.userProfile});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final ProfileService _profileService = ProfileService();

  late Map<String, dynamic> customerProfile;
  bool isLoading = true;
  String? userId;

  @override
  void initState() {
    super.initState();
    // Assign from required non-nullable userProfile
    customerProfile = widget.userProfile;
    isLoading = false;

    if (customerProfile.isEmpty) {
      _initUserIdAndLoad();
    }
  }

  Future<void> _initUserIdAndLoad() async {
    final user = await AuthService().currentUser;
    userId = user?['id'];
    if (userId != null) {
      _loadProfile();
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadProfile() async {
    final profile = await _profileService.getUserProfile(userId!);
    if (profile != null) {
      if (!mounted) return;
      setState(() {
        customerProfile = profile;
        isLoading = false;
      });
    } else {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  void _goToEditProfile() async {
    final result = await Navigator.pushNamed(
      context,
      '/edit-profile',
      arguments: customerProfile,
    );
    if (result is Map<String, dynamic>) {
      await _profileService.updateUserProfile(userId!, result);
      _loadProfile();
    }
  }

  void _goToKyc() {
    Navigator.pushNamed(context, '/kyc', arguments: userId)
        .then((_) => _loadProfile());
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (userId == null && customerProfile.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to access your profile')),
      );
    }

    final bool isCertified = customerProfile['certified'] == true ||
        customerProfile['kycStatus'] == 'approved';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Profile',
            onPressed: _goToEditProfile,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: customerProfile.isEmpty
            ? const Center(child: Text('No profile data found.'))
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundImage: customerProfile['photoURL'] != null
                              ? NetworkImage(customerProfile['photoURL'])
                              : null,
                          child: customerProfile['photoURL'] == null
                              ? const Icon(Icons.person, size: 60)
                              : null,
                        ),
                        if (isCertified)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8.0, right: 8.0),
                            child: Icon(Icons.verified,
                                color: Colors.blue, size: 30),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          customerProfile['name'] ?? 'No Name',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        if (isCertified)
                          const Padding(
                            padding: EdgeInsets.only(left: 8.0),
                            child: Icon(Icons.verified,
                                color: Colors.blue, size: 24),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        customerProfile['email'] ?? 'No Email',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Phone: ${customerProfile['phone'] ?? 'Not set'}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'KYC Status: ${customerProfile['kycStatus'] ?? 'Not Submitted'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.verified_user),
                      label: const Text('Submit / Update KYC'),
                      onPressed: _goToKyc,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

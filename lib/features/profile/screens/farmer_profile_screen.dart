import 'package:flutter/material.dart';
import 'package:makit/core/services/auth_service.dart';
import 'package:makit/core/services/profile_service.dart';
import '../../investments/models/investment_model.dart';
import 'package:makit/core/services/investment_service.dart';

class FarmerProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userProfile;

  const FarmerProfileScreen({super.key, required this.userProfile});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final InvestmentService _investmentService = InvestmentService();

  late Map<String, dynamic> farmerProfile;
  bool isLoading = true;
  String? userId;

  @override
  void initState() {
    super.initState();
    farmerProfile = widget.userProfile;
    isLoading = false;

    if (farmerProfile.isEmpty) {
      _initUserIdAndLoad();
    } else {
      userId = farmerProfile['id'];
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
        farmerProfile = profile;
        userId = profile['id'] ?? userId;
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
      arguments: farmerProfile,
    );
    if (result is Map<String, dynamic>) {
      await _profileService.updateUserProfile(userId!, result);
      _loadProfile();
    }
  }

  void _goToAddProduct() {
    Navigator.pushNamed(context, '/add-product').then((_) => _loadProfile());
  }

  void _goToAddInvestment() {
    Navigator.pushNamed(context, '/add-investment', arguments: userId)
        .then((_) => _loadProfile());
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

    if (userId == null && farmerProfile.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to access your profile')),
      );
    }

    final bool isCertified = farmerProfile['certified'] == true ||
        farmerProfile['kycStatus'] == 'approved';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Profile',
            onPressed: _goToEditProfile,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: farmerProfile.isEmpty
            ? const Center(child: Text('No profile data found.'))
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundImage: farmerProfile['photoURL'] != null
                                ? NetworkImage(farmerProfile['photoURL'])
                                : null,
                            child: farmerProfile['photoURL'] == null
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
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            farmerProfile['name'] ?? 'No Name',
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
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        farmerProfile['email'] ?? 'No Email',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Farm Details',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        'Farm Name: ${farmerProfile['farmName'] ?? 'Not set'}'),
                    Text(
                        'Farm Location: ${farmerProfile['farmLocation'] ?? 'Not set'}'),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Add New Product'),
                      onPressed: _goToAddProduct,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.attach_money),
                      label: const Text('Add New Investment'),
                      onPressed: _goToAddInvestment,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'KYC Status: ${farmerProfile['kycStatus'] ?? 'Not Submitted'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.verified_user),
                      label: const Text('Submit / Update KYC'),
                      onPressed: _goToKyc,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'My Investments',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    StreamBuilder<List<Investment>>(
                      stream:
                          _investmentService.streamInvestmentsByFarmer(userId!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(
                              child: Text('Error: ${snapshot.error}'));
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(
                              child: Text('No investments found.'));
                        }
                        final investments = snapshot.data!;
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: investments.length,
                          itemBuilder: (context, index) {
                            final investment = investments[index];
                            return ListTile(
                              title: Text(investment.title),
                              subtitle: Text(
                                  '${investment.rateOfReturn.toStringAsFixed(2)}% return • ${investment.durationMonths} months'),
                              leading: investment.imageUrl.isNotEmpty
                                  ? Image.network(investment.imageUrl,
                                      width: 50, height: 50, fit: BoxFit.cover)
                                  : const Icon(Icons.show_chart),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/investment-detail',
                                  arguments: investment,
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

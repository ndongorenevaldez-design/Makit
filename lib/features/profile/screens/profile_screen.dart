import 'package:flutter/material.dart';
import 'package:makit/core/services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();

  Map<String, dynamic>? userProfile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final doc = await _profileService.getUserProfile(widget.userId);
    if (doc.exists) {
      setState(() {
        userProfile = doc.data();
        isLoading = false;
      });
    }
  }

  void _navigateEdit() async {
    final updatedProfile = await Navigator.pushNamed(context, '/edit-profile',
        arguments: userProfile);
    if (updatedProfile is Map<String, dynamic>) {
      // Save updated profile and refresh
      await _profileService.updateUserProfile(widget.userId, updatedProfile);
      _loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || userProfile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final role = userProfile!['role'] ?? 'customer';
    final kycStatus = userProfile!['kycStatus'] ?? 'Not Submitted';
    final bool isCertified =
        userProfile!['certified'] == true || kycStatus == 'approved';

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _navigateEdit),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: NetworkImage(userProfile!['photoURL'] ?? ''),
                  child: userProfile!['photoURL'] == null
                      ? const Icon(Icons.person, size: 60)
                      : null,
                ),
                if (isCertified)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 4.0, right: 4.0),
                    child: Icon(Icons.verified, color: Colors.blue, size: 30),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  userProfile!['name'] ?? 'No Name',
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                if (isCertified)
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Icon(Icons.verified, color: Colors.blue, size: 24),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              userProfile!['email'] ?? 'No Email',
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (role == 'farmer') ...[
              ListTile(
                title: const Text('Farm Name'),
                subtitle: Text(userProfile!['farmName'] ?? 'Not set'),
              ),
              ListTile(
                title: const Text('Farm Location'),
                subtitle: Text(userProfile!['farmLocation'] ?? 'Not set'),
              ),
            ] else ...[
              ListTile(
                title: const Text('Phone'),
                subtitle: Text(userProfile!['phone'] ?? 'Not set'),
              ),
            ],
            const SizedBox(height: 24),
            ListTile(
              title: const Text('KYC Status'),
              subtitle: Text(kycStatus),
              trailing: ElevatedButton(
                child: const Text('Submit KYC'),
                onPressed: () {
                  Navigator.pushNamed(context, '/kyc',
                      arguments: widget.userId);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

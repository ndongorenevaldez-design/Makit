import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userProfile;

  const EditProfileScreen({super.key, required this.userProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _farmNameController;
  late TextEditingController _farmLocationController;

  late String _role;

  @override
  void initState() {
    super.initState();

    _role = widget.userProfile['role'] ?? 'customer';
    _nameController =
        TextEditingController(text: widget.userProfile['name'] ?? '');

    if (_role == 'farmer') {
      _farmNameController =
          TextEditingController(text: widget.userProfile['farmName'] ?? '');
      _farmLocationController =
          TextEditingController(text: widget.userProfile['farmLocation'] ?? '');
    } else {
      _phoneController =
          TextEditingController(text: widget.userProfile['phone'] ?? '');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    if (_role == 'farmer') {
      _farmNameController.dispose();
      _farmLocationController.dispose();
    } else {
      _phoneController.dispose();
    }
    super.dispose();
  }

  void _saveProfile() {
    final updatedData = <String, dynamic>{
      'name': _nameController.text.trim(),
    };

    if (_role == 'farmer') {
      updatedData['farmName'] = _farmNameController.text.trim();
      updatedData['farmLocation'] = _farmLocationController.text.trim();
    } else {
      updatedData['phone'] = _phoneController.text.trim();
    }
    // Here you should call your ProfileService to save changes in Firestore

    Navigator.pop(context, updatedData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 14),
            if (_role == 'farmer') ...[
              TextField(
                controller: _farmNameController,
                decoration: const InputDecoration(labelText: 'Farm Name'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _farmLocationController,
                decoration: const InputDecoration(labelText: 'Farm Location'),
              ),
            ] else ...[
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
            ],
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveProfile,
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}

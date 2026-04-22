class ProfileService {
  // Hardcoded mock profiles
  final Map<String, Map<String, dynamic>> _mockProfiles = {
    'mock-user-123': {
      'id': 'mock-user-123',
      'name': 'John the Farmer',
      'email': 'farmer@makit.com',
      'role': 'farmer',
      'farmName': 'Green Acres',
      'farmLocation': 'Valley Region',
      'photoURL': null,
      'certified': true,
      'kycStatus': 'approved',
    },
    'mock-customer-123': {
      'id': 'mock-customer-123',
      'name': 'Alice the Buyer',
      'email': 'buyer@makit.com',
      'role': 'customer',
      'phone': '+1234567890',
      'photoURL': null,
      'certified': false,
      'kycStatus': 'pending',
    }
  };

  /// Fetch user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockProfiles[userId] ?? _mockProfiles.values.first;
  }

  /// Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (_mockProfiles.containsKey(userId)) {
      _mockProfiles[userId] = {..._mockProfiles[userId]!, ...data};
    }
  }

  /// Submit KYC
  Future<void> submitKyc(String userId, Map<String, dynamic> kycData) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// Get farms (mock list)
  Stream<List<Map<String, dynamic>>> getFarmsByFarmer(String farmerId) async* {
    yield [
      {'id': 'f1', 'farmerId': farmerId, 'name': 'Green Acres'}
    ];
  }

  /// Get active investments (mock list)
  Stream<List<Map<String, dynamic>>> getActiveInvestments() async* {
    yield [];
  }
}

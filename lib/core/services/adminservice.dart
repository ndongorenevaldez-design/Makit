import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final FirebaseFirestore _firestore;

  AdminService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Fetches list of users pending KYC approval
  Stream<List<Map<String, dynamic>>> streamPendingKycUsers() {
    return _firestore
        .collection('users')
        .where('kycStatus', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['uid'] = doc.id;
              return data;
            }).toList());
  }

  // Approve and certify user
  Future<void> approveUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'kycStatus': 'approved',
      'certified': true,
    });
  }

  // Reject KYC for user
  Future<void> rejectUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'kycStatus': 'rejected',
      'certified': false,
    });
  }

  // Get stats as live stream from Firestore or Aggregated doc
  Stream<Map<String, dynamic>> streamPlatformStats() {
    return _firestore.collection('appStats').doc('main').snapshots().map((doc) {
      if (!doc.exists) return {};
      return doc.data() ?? {};
    });
  }
}

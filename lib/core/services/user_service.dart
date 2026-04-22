import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makit/features/users/models/user_profile.dart';

class UserService {
  final CollectionReference _usersCollection =
      FirebaseFirestore.instance.collection('users');

  final Map<String, UserProfile> _cache = {};

  Future<UserProfile?> getUserProfile(String userId) async {
    if (_cache.containsKey(userId)) {
      return _cache[userId];
    }
    final doc = await _usersCollection.doc(userId).get();
    if (doc.exists) {
      final profile =
          UserProfile.fromMap(doc.id, doc.data()! as Map<String, dynamic>);
      _cache[userId] = profile;
      return profile;
    }
    return null;
  }

  Stream<UserProfile?> streamUserProfile(String userId) {
    return _usersCollection.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        final profile =
            UserProfile.fromMap(doc.id, doc.data()! as Map<String, dynamic>);
        _cache[userId] = profile;
        return profile;
      }
      return null;
    });
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    await _usersCollection
        .doc(profile.id)
        .set(profile.toMap(), SetOptions(merge: true));
    _cache[profile.id] = profile;
  }
}

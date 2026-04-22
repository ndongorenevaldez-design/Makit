class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  factory UserProfile.fromMap(String id, Map<String, dynamic> map) {
    return UserProfile(
      id: id,
      name: map['name'] ?? 'Unknown',
      email: map['email'] ?? '',
      avatarUrl: map['avatarUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}

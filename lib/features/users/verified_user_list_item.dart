import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;

class VerifiedUserListItem extends StatelessWidget {
  final Map<String, dynamic> userData;

  const VerifiedUserListItem({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final bool isCertified =
        userData['certified'] == true || userData['kycStatus'] == 'approved';

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: userData['profileImageUrl'] != null
            ? NetworkImage(userData['profileImageUrl'])
            : null,
        child: userData['profileImageUrl'] == null
            ? const Icon(Icons.person)
            : null,
      ),
      title: Row(
        children: [
          Expanded(child: Text(userData['name'] ?? 'Unknown')),
          if (isCertified)
            badges.Badge(
              position: badges.BadgePosition.topEnd(top: -8, end: -8),
              badgeContent:
                  const Icon(Icons.check, color: Colors.white, size: 14),
              badgeStyle: badges.BadgeStyle(
                badgeColor: Colors.blue,
              ),
              child: const SizedBox.shrink(),
            ),
        ],
      ),
      subtitle: Text(userData['email'] ?? ''),
    );
  }
}

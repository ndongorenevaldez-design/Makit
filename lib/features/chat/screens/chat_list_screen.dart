import 'package:flutter/material.dart';
import 'package:makit/features/chat/models/chat_model.dart';
import 'package:makit/core/services/chat_service.dart';
import 'package:makit/features/users/models/user_profile.dart';
import 'package:makit/core/services/user_service.dart';
import 'package:makit/features/chat/screens/direct_chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  final String currentUserId;

  const ChatListScreen({super.key, required this.currentUserId});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();

  final Map<String, UserProfile> _userProfilesCache = {};

  Future<UserProfile?> _getUserProfile(String userId) async {
    if (_userProfilesCache.containsKey(userId)) {
      return _userProfilesCache[userId];
    }
    final profile = await _userService.getUserProfile(userId);
    if (profile != null) {
      _userProfilesCache[userId] = profile;
    }
    return profile;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conversations')),
      body: StreamBuilder<List<Chat>>(
        stream: _chatService.streamUserChats(widget.currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No conversations found.'));
          }
          final chats = snapshot.data!;
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final otherUserId = chat.participantIds
                  .firstWhere((id) => id != widget.currentUserId);

              return FutureBuilder<UserProfile?>(
                future: _getUserProfile(otherUserId),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const ListTile(
                      leading: CircleAvatar(child: CircularProgressIndicator()),
                      title: Text('Loading...'),
                    );
                  }
                  final userProfile = userSnapshot.data;
                  return ListTile(
                    leading:
                        userProfile != null && userProfile.avatarUrl != null
                            ? CircleAvatar(
                                backgroundImage:
                                    NetworkImage(userProfile.avatarUrl!))
                            : CircleAvatar(
                                child: Text(
                                    userProfile?.name[0].toUpperCase() ?? '?')),
                    title: Text(userProfile?.name ?? 'Unknown User'),
                    subtitle: Text(chat.lastMessage),
                    trailing: Text(
                      chat.lastUpdated.toLocal().toString().substring(0, 16),
                      style: const TextStyle(fontSize: 12),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DirectChatScreen(
                              chat: chat, currentUserId: widget.currentUserId),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

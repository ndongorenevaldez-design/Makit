import 'package:makit/features/chat/models/message_model.dart';
import 'package:makit/features/chat/models/chat_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // for listEquals helper

class ChatService {
  final CollectionReference _chatCollection =
      FirebaseFirestore.instance.collection('chats');
  final CollectionReference _messageCollection =
      FirebaseFirestore.instance.collection('messages');

  // Create or get an existing chat based on participants, chatType, and optional entityId
  Future<Chat> createOrGetChat(
    List<String> participantIds, {
    String chatType = "direct",
    String? entityId,
  }) async {
    Query query = _chatCollection
        .where('chatType', isEqualTo: chatType)
        .where('participantIds', arrayContainsAny: participantIds);

    if (entityId != null && entityId.isNotEmpty) {
      query = query.where('entityId', isEqualTo: entityId);
    }

    final existingChatsSnapshot = await query.get();

    for (var doc in existingChatsSnapshot.docs) {
      final data = doc.data()! as Map<String, dynamic>;
      List<String> existingParticipants =
          List<String>.from(data['participantIds'] ?? []);

      // Check exact match for participants ignoring order
      if (_listsEqualIgnoreOrder(existingParticipants, participantIds)) {
        return Chat.fromMap(doc.id, data);
      }
    }

    // Create new chat if none found
    final newChatData = {
      'participantIds': participantIds,
      'chatType': chatType,
      'entityId': entityId ?? '',
      'lastMessage': '',
      'lastUpdated': Timestamp.now(),
    };
    final docRef = await _chatCollection.add(newChatData);
    return Chat.fromMap(docRef.id, newChatData);
  }

  // Send a message to the chat
  Future<void> sendMessage(Message message) async {
    final newMessage = {
      'chatId': message.chatId,
      'senderId': message.senderId,
      'content': message.content,
      'timestamp': Timestamp.fromDate(message.timestamp),
    };

    await _messageCollection.add(newMessage);

    // Update last message and timestamp in chat document
    await _chatCollection.doc(message.chatId).update({
      'lastMessage': message.content,
      'lastUpdated': Timestamp.fromDate(message.timestamp),
    });
  }

  // Stream chat messages ordered by timestamp descending
  Stream<List<Message>> streamChatMessages(String chatId) {
    return _messageCollection
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              return Message.fromMap(
                  doc.id, doc.data()! as Map<String, dynamic>);
            }).toList());
  }

  // Helper to compare two lists ignoring order
  bool _listsEqualIgnoreOrder(List<String> a, List<String> b) {
    final sortedA = [...a]..sort();
    final sortedB = [...b]..sort();
    return listEquals(sortedA, sortedB);
  }

  // Optionally: stream user chats by user ID (fetch chats where they participate)
  Stream<List<Chat>> streamUserChats(String userId) {
    return _chatCollection
        .where('participantIds', arrayContains: userId)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                Chat.fromMap(doc.id, doc.data()! as Map<String, dynamic>))
            .toList());
  }
}

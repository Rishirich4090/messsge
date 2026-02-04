import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:messsge/models/chat_model.dart';
import 'package:messsge/models/message_model.dart';
import 'package:messsge/core/constants/constants.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  /// Get or create chat between two users
  Future<String> getOrCreateChat(String userId1, String userId2) async {
    try {
      // Check if chat already exists
      final existingChats = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('userIds', arrayContains: userId1)
          .get();

      for (var doc in existingChats.docs) {
        final chat = ChatModel.fromFirestore(doc);
        if (chat.userIds.contains(userId2)) {
          return doc.id;
        }
      }

      // Create new chat
      final chatId = _uuid.v4();
      final newChat = ChatModel(
        chatId: chatId,
        userIds: [userId1, userId2],
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        unreadCount: {userId1: 0, userId2: 0},
      );

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .set(newChat.toFirestore());

      return chatId;
    } catch (e) {
      throw 'Failed to create chat: ${e.toString()}';
    }
  }

  /// Get user's chats stream
  Stream<List<ChatModel>> getUserChatsStream(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('userIds', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatModel.fromFirestore(doc))
              .toList();
        });
  }

  /// Send message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    try {
      final messageId = _uuid.v4();
      final message = MessageModel(
        messageId: messageId,
        senderId: senderId,
        text: text,
        timestamp: DateTime.now(),
      );

      // Add message to messages subcollection
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .set(message.toFirestore());

      // Update chat's last message and unread count
      final chatRef = _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId);

      final chatDoc = await chatRef.get();
      final chat = ChatModel.fromFirestore(chatDoc);
      final updatedUnreadCount = Map<String, int>.from(chat.unreadCount);
      updatedUnreadCount[receiverId] =
          (updatedUnreadCount[receiverId] ?? 0) + 1;

      await chatRef.update({
        'lastMessage': text,
        'lastMessageTime': Timestamp.fromDate(message.timestamp),
        'unreadCount': updatedUnreadCount,
      });
    } catch (e) {
      throw 'Failed to send message: ${e.toString()}';
    }
  }

  /// Get messages stream for a chat
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection(AppConstants.messagesCollection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MessageModel.fromFirestore(doc))
              .toList();
        });
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      final chatRef = _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId);

      final chatDoc = await chatRef.get();
      final chat = ChatModel.fromFirestore(chatDoc);
      final updatedUnreadCount = Map<String, int>.from(chat.unreadCount);
      updatedUnreadCount[userId] = 0;

      await chatRef.update({'unreadCount': updatedUnreadCount});
    } catch (e) {
      throw 'Failed to mark messages as read: ${e.toString()}';
    }
  }

  /// Get chat by ID
  Future<ChatModel?> getChatById(String chatId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .get();

      if (doc.exists) {
        return ChatModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Failed to get chat: ${e.toString()}';
    }
  }
}

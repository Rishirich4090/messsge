import 'package:flutter/material.dart';
import 'package:messsge/services/chat_service.dart';
import 'package:messsge/models/chat_model.dart';
import 'package:messsge/models/message_model.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<ChatModel> _chats = [];
  List<MessageModel> _messages = [];
  String? _currentChatId;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<ChatModel> get chats => _chats;
  List<MessageModel> get messages => _messages;
  String? get currentChatId => _currentChatId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize chats stream for a user
  void initializeChatsStream(String userId) {
    _chatService.getUserChatsStream(userId).listen((chatList) {
      _chats = chatList;
      notifyListeners();
    });
  }

  /// Initialize messages stream for a chat
  void initializeMessagesStream(String chatId) {
    _currentChatId = chatId;
    _chatService.getMessagesStream(chatId).listen((messageList) {
      _messages = messageList;
      notifyListeners();
    });
  }

  /// Get or create chat
  Future<String?> getOrCreateChat(String userId1, String userId2) async {
    _setLoading(true);
    _clearError();

    try {
      final chatId = await _chatService.getOrCreateChat(userId1, userId2);
      _setLoading(false);
      return chatId;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return null;
    }
  }

  /// Send message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;

    _clearError();

    try {
      await _chatService.sendMessage(
        chatId: chatId,
        senderId: senderId,
        receiverId: receiverId,
        text: text.trim(),
      );
    } catch (e) {
      _setError(e.toString());
    }
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      await _chatService.markMessagesAsRead(chatId, userId);
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  /// Clear current chat
  void clearCurrentChat() {
    _currentChatId = null;
    _messages = [];
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}

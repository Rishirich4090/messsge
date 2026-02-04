import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:messsge/providers/auth_provider.dart';
import 'package:messsge/providers/chat_provider.dart';
import 'package:messsge/providers/user_provider.dart';
import 'package:messsge/services/user_service.dart';
import 'package:messsge/widgets/user_avatar.dart';
import 'package:messsge/widgets/loading_indicator.dart';
import 'package:messsge/core/utils/date_utils.dart';
import 'package:messsge/screens/chat_screen/chat_screen.dart';
import 'package:messsge/screens/profile/my_profile_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final UserService _userService = UserService();
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    if (authProvider.currentUserId != null) {
      chatProvider.initializeChatsStream(authProvider.currentUserId!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() {
      _isSearching = true;
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    context.read<UserProvider>().clearSearchResults();
  }

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      context.read<UserProvider>().clearSearchResults();
      return;
    }

    // Search by phone if query starts with +
    if (query.startsWith('+')) {
      await context.read<UserProvider>().searchUsersByPhone(query.trim());
    } else {
      await context.read<UserProvider>().searchUsersByName(query.trim());
    }
  }

  Future<void> _startChat(String otherUserId) async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    if (authProvider.currentUserId == null) return;

    final chatId = await chatProvider.getOrCreateChat(
      authProvider.currentUserId!,
      otherUserId,
    );

    if (chatId != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              ChatScreen(chatId: chatId, otherUserId: otherUserId),
        ),
      );
      _stopSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search by name or phone...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: _searchUsers,
              )
            : const Text('Chats'),
        actions: [
          if (_isSearching)
            IconButton(icon: const Icon(Icons.close), onPressed: _stopSearch)
          else
            IconButton(icon: const Icon(Icons.search), onPressed: _startSearch),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MyProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: _isSearching ? _buildSearchResults() : _buildChatList(),
    );
  }

  Widget _buildSearchResults() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        if (userProvider.isLoading) {
          return const LoadingIndicator(message: 'Searching...');
        }

        if (userProvider.searchResults.isEmpty) {
          return const Center(child: Text('No users found'));
        }

        return ListView.builder(
          itemCount: userProvider.searchResults.length,
          itemBuilder: (context, index) {
            final user = userProvider.searchResults[index];
            final authProvider = context.read<AuthProvider>();

            // Don't show current user in search results
            if (user.userId == authProvider.currentUserId) {
              return const SizedBox.shrink();
            }

            return ListTile(
              leading: UserAvatar(name: user.name, radius: 24),
              title: Text(user.name),
              subtitle: Text('${user.age} years • ${user.gender}'),
              onTap: () => _startChat(user.userId),
            );
          },
        );
      },
    );
  }

  Widget _buildChatList() {
    return Consumer2<ChatProvider, AuthProvider>(
      builder: (context, chatProvider, authProvider, _) {
        if (chatProvider.chats.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No chats yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Search for users to start chatting',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: chatProvider.chats.length,
          itemBuilder: (context, index) {
            final chat = chatProvider.chats[index];
            final otherUserId = chat.getOtherUserId(
              authProvider.currentUserId!,
            );
            final unreadCount = chat.getUnreadCountForUser(
              authProvider.currentUserId!,
            );

            return FutureBuilder(
              future: _userService.getUserById(otherUserId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }

                final otherUser = snapshot.data!;

                return ListTile(
                  leading: UserAvatar(name: otherUser.name, radius: 24),
                  title: Text(
                    otherUser.name,
                    style: TextStyle(
                      fontWeight: unreadCount > 0
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    chat.lastMessage.isEmpty
                        ? 'No messages yet'
                        : chat.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateTimeUtils.formatChatListTime(chat.lastMessageTime),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      if (unreadCount > 0) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          chatId: chat.chatId,
                          otherUserId: otherUserId,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

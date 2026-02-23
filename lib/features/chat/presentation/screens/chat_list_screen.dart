import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../config/routes.dart';
import '../../../../config/theme.dart';
import '../../../../shared/models/chat_model.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../providers/chat_providers.dart';

/// Chat list screen
class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(chatsWithUsersProvider);
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // TODO: Show menu
            },
          ),
        ],
      ),
      body: chatsAsync.when(
        data: (chats) {
          if (chats.isEmpty) {
            return const _EmptyChatsView();
          }
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chatWithUser = chats[index];
              return _ChatListTile(
                chat: chatWithUser.chat,
                displayName: chatWithUser.getDisplayName(currentUserId),
                avatarUrl: chatWithUser.getAvatarUrl(currentUserId),
                currentUserId: currentUserId,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.chatDetail,
                    arguments: {
                      'chatId': chatWithUser.chat.chatId,
                      'otherUserId': chatWithUser.otherUser?.uid,
                      'otherUserName': chatWithUser.getDisplayName(currentUserId),
                    },
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.contacts);
        },
        child: const Icon(Icons.chat),
      ),
    );
  }
}

/// Empty chats view
class _EmptyChatsView extends StatelessWidget {
  const _EmptyChatsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: context.isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'No chats yet',
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Start a conversation with your contacts',
            style: context.textTheme.bodyMedium?.copyWith(
                  color: context.isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

/// Chat list tile
class _ChatListTile extends StatelessWidget {
  final ChatModel chat;
  final String displayName;
  final String? avatarUrl;
  final String currentUserId;
  final VoidCallback onTap;

  const _ChatListTile({
    required this.chat,
    required this.displayName,
    this.avatarUrl,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unreadCount = chat.getUnreadCount(currentUserId);
    final hasUnread = unreadCount > 0;

    return ListTile(
      onTap: onTap,
      leading: UserAvatar(
        imageUrl: avatarUrl,
        name: displayName,
        size: 56,
        showOnlineIndicator: !chat.isGroup,
        isOnline: false, // TODO: Get from presence
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              displayName,
              style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (chat.lastTimestamp != null)
            Text(
              _formatTime(chat.lastTimestamp!),
              style: context.textTheme.bodySmall?.copyWith(
                    color: hasUnread
                        ? AppColors.primary
                        : (context.isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondary),
                    fontWeight: hasUnread ? FontWeight.bold : null,
                  ),
            ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              chat.lastMessage ?? 'No messages yet',
              style: context.textTheme.bodyMedium?.copyWith(
                    color: hasUnread
                        ? (context.isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimary)
                        : (context.isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondary),
                    fontWeight: hasUnread ? FontWeight.w500 : null,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (hasUnread)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);

    if (messageDate == today) {
      return DateFormat.Hm().format(time);
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else if (now.difference(time).inDays < 7) {
      return DateFormat.E().format(time);
    } else {
      return DateFormat.Md().format(time);
    }
  }
}

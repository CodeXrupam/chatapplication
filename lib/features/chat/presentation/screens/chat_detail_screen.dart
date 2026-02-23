import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../config/theme.dart';
import '../../../../shared/models/message_model.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../providers/chat_providers.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/message_input.dart';

/// Chat detail screen
class ChatDetailScreen extends ConsumerStatefulWidget {
  final String? chatId;
  final String? otherUserId;
  final String? otherUserName;

  const ChatDetailScreen({
    super.key,
    this.chatId,
    this.otherUserId,
    this.otherUserName,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _replyingToMessageId;
  String? _replyingToText;
  String? _replyingToSenderId;

  @override
  void initState() {
    super.initState();
    // Set selected chat
    if (widget.chatId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedChatIdProvider.notifier).state = widget.chatId;
        // Mark chat as read
        ref.read(chatActionsProvider).markChatAsRead(widget.chatId!);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _onReply(MessageModel message) {
    setState(() {
      _replyingToMessageId = message.messageId;
      _replyingToText = message.text;
      _replyingToSenderId = message.senderId;
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingToMessageId = null;
      _replyingToText = null;
      _replyingToSenderId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';
    final chatId = widget.chatId;

    if (chatId == null) {
      return const Scaffold(
        body: Center(child: Text('Chat not found')),
      );
    }

    final messagesAsync = ref.watch(chatMessagesProvider(chatId));
    final typingUsersAsync = ref.watch(typingUsersProvider(chatId));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            UserAvatar(
              name: widget.otherUserName ?? 'Unknown',
              size: 40,
              showOnlineIndicator: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUserName ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  typingUsersAsync.when(
                    data: (typingUsers) {
                      if (typingUsers.isNotEmpty) {
                        return const Text(
                          'typing...',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.typing,
                          ),
                        );
                      }
                      return const Text(
                        'online',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });

                if (messages.isEmpty) {
                  return const Center(
                    child: Text('No messages yet. Start chatting!'),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == currentUserId;
                    final showDate = index == 0 ||
                        !_isSameDay(
                          messages[index - 1].timestamp,
                          message.timestamp,
                        );

                    return Column(
                      children: [
                        if (showDate) _DateSeparator(date: message.timestamp),
                        ChatBubble(
                          message: message,
                          isMe: isMe,
                          onReply: () => _onReply(message),
                          onDelete: isMe
                              ? () => _deleteMessage(message.messageId)
                              : null,
                        ),
                      ],
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
            ),
          ),
          MessageInput(
            chatId: chatId,
            replyingToMessageId: _replyingToMessageId,
            replyingToText: _replyingToText,
            onCancelReply: _cancelReply,
            onMessageSent: _scrollToBottom,
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _deleteMessage(String messageId) {
    ref.read(chatActionsProvider).deleteMessage(
          widget.chatId!,
          messageId,
        );
  }
}

/// Date separator widget
class _DateSeparator extends StatelessWidget {
  final DateTime date;

  const _DateSeparator({required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: context.isDark
                ? AppColors.darkSurface
                : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _formatDate(date),
            style: TextStyle(
              fontSize: 12,
              color: context.isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else if (now.difference(date).inDays < 7) {
      return DateFormat.EEEE().format(date);
    } else {
      return DateFormat.yMMMd().format(date);
    }
  }
}

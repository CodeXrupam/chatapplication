import 'package:flutter/material.dart';
import '../../../../config/constants.dart';
import '../../../../config/theme.dart';
import '../../../../shared/models/message_model.dart';

/// Chat bubble widget
class ChatBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback? onReply;
  final VoidCallback? onDelete;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onReply,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDeleted = message.isDeleted;
    final hasMedia = message.hasMedia;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          left: isMe ? 64 : 8,
          right: isMe ? 8 : 64,
          top: 4,
          bottom: 4,
        ),
        child: GestureDetector(
          onLongPress: () => _showMessageOptions(context),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // Reply preview
              if (message.isReply && !isDeleted)
                _buildReplyPreview(context),

              // Message bubble
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isDeleted
                      ? Colors.grey.shade400
                      : (isMe
                          ? (context.isDark
                              ? AppColors.darkOutgoingBubble
                              : AppColors.lightOutgoingBubble)
                          : (context.isDark
                              ? AppColors.darkIncomingBubble
                              : AppColors.lightIncomingBubble)),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isMe ? 16 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Media content
                    if (hasMedia && !isDeleted)
                      _buildMediaContent(context),

                    // Text content
                    if (message.text != null && message.text!.isNotEmpty)
                      Text(
                        message.displayText,
                        style: TextStyle(
                          color: isDeleted
                              ? Colors.grey.shade600
                              : (context.isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimary),
                          fontStyle:
                              isDeleted ? FontStyle.italic : FontStyle.normal,
                        ),
                      ),

                    // Timestamp and status
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(message.timestamp),
                          style: TextStyle(
                            fontSize: 11,
                            color: context.isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (isMe && !isDeleted) ...[
                          const SizedBox(width: 4),
                          _buildMessageStatus(),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplyPreview(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: (isMe ? Colors.green.shade700 : Colors.grey.shade300)
            .withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.replyToSenderId == message.senderId ? 'You' : 'Reply',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isMe ? Colors.white70 : Colors.black54,
            ),
          ),
          Text(
            message.replyToText ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isMe ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaContent(BuildContext context) {
    switch (message.type) {
      case MessageType.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            message.mediaUrl!,
            width: 200,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: 200,
                height: 150,
                color: Colors.grey.shade300,
                child: const Center(child: CircularProgressIndicator()),
              );
            },
          ),
        );
      case MessageType.video:
        return Container(
          width: 200,
          height: 150,
          color: Colors.black,
          child: const Icon(
            Icons.play_circle_outline,
            color: Colors.white,
            size: 48,
          ),
        );
      case MessageType.voice:
        return Container(
          width: 200,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.mic),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 2,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              const Text('0:15'),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMessageStatus() {
    if (message.isRead) {
      return const Icon(
        Icons.done_all,
        size: 14,
        color: AppColors.read,
      );
    } else if (message.isDelivered) {
      return const Icon(
        Icons.done_all,
        size: 14,
        color: Colors.grey,
      );
    } else {
      return const Icon(
        Icons.done,
        size: 14,
        color: Colors.grey,
      );
    }
  }

  void _showMessageOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(context);
                onReply?.call();
              },
            ),
            if (isMe && !message.isDeleted)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  onDelete?.call();
                },
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

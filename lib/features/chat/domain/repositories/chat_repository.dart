import '../../../../core/utils/result.dart';
import '../../../../shared/models/chat_model.dart';
import '../../../../shared/models/message_model.dart' show MessageModel, MessageType;

/// Repository interface for chat operations
abstract class ChatRepository {
  /// Get all chats for a user
  Stream<List<ChatModel>> getChats(String userId);

  /// Get a single chat by ID
  Future<Result<ChatModel>> getChat(String chatId);

  /// Create a new individual chat
  Future<Result<ChatModel>> createIndividualChat(
    String currentUserId,
    String otherUserId,
  );

  /// Create a new group chat
  Future<Result<ChatModel>> createGroupChat({
    required String adminId,
    required List<String> participants,
    required String groupName,
    String? groupPhoto,
  });

  /// Update group info
  Future<Result<void>> updateGroupInfo({
    required String chatId,
    String? groupName,
    String? groupPhoto,
  });

  /// Add participants to group
  Future<Result<void>> addGroupParticipants(
    String chatId,
    List<String> userIds,
  );

  /// Remove participant from group
  Future<Result<void>> removeGroupParticipant(
    String chatId,
    String userId,
  );

  /// Leave group
  Future<Result<void>> leaveGroup(String chatId, String userId);

  /// Delete chat
  Future<Result<void>> deleteChat(String chatId);

  /// Mark chat as read
  Future<Result<void>> markChatAsRead(String chatId, String userId);

  /// Get messages for a chat with pagination
  Stream<List<MessageModel>> getMessages(
    String chatId, {
    int limit = 20,
    String? lastMessageId,
  });

  /// Send a message
  Future<Result<MessageModel>> sendMessage({
    required String chatId,
    required String senderId,
    String? text,
    MessageType type = MessageType.text,
    String? mediaUrl,
    String? mediaName,
    int? mediaSize,
    String? replyToMessageId,
    String? replyToText,
    String? replyToSenderId,
  });

  /// Delete a message
  Future<Result<void>> deleteMessage(String chatId, String messageId);

  /// Mark message as read
  Future<Result<void>> markMessageAsRead(
    String chatId,
    String messageId,
    String userId,
  );

  /// Mark message as delivered
  Future<Result<void>> markMessageAsDelivered(
    String chatId,
    String messageId,
    String userId,
  );

  /// Upload media file
  Future<Result<String>> uploadMedia({
    required String chatId,
    required String messageId,
    required String filePath,
    required String fileName,
    void Function(double progress)? onProgress,
  });
}

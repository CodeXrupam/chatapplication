import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/services/presence_service.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/chat_model.dart';
import '../../../../shared/models/message_model.dart';
import '../../../../shared/models/user_model.dart';
import '../../../auth/data/repositories/user_repository_impl.dart';
import '../../../auth/domain/repositories/user_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
export '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/repositories/chat_repository.dart';

// ==================== Repository Providers ====================

/// Chat repository provider
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl();
});

/// User repository provider
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl();
});

/// Firebase service provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

/// Presence service provider
final presenceServiceProvider = Provider<PresenceService>((ref) {
  return PresenceService();
});

// ==================== Current User Provider ====================
// currentUserIdProvider is imported from auth_provider.dart

/// Current user stream provider
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);
  final userRepo = ref.watch(userRepositoryProvider);
  return userRepo.getUserStream(userId);
});

// ==================== Chat List Providers ====================

/// Chat list stream provider
final chatListProvider = StreamProvider<List<ChatModel>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value([]);
  final chatRepo = ref.watch(chatRepositoryProvider);
  return chatRepo.getChats(userId);
});

/// Chat list with user details provider
final chatsWithUsersProvider = FutureProvider<List<ChatWithUser>>((ref) async {
  final chatsAsync = ref.watch(chatListProvider);
  final userRepo = ref.watch(userRepositoryProvider);
  final currentUserId = ref.watch(currentUserIdProvider) ?? '';

  return chatsAsync.when(
    data: (chats) async {
      final result = <ChatWithUser>[];

      for (final chat in chats) {
        if (chat.isGroup) {
          result.add(ChatWithUser(chat: chat, otherUser: null));
        } else {
          final otherUserId = chat.getOtherParticipantId(currentUserId);
          if (otherUserId != null && otherUserId.isNotEmpty) {
            final userResult = await userRepo.getUser(otherUserId);
            result.add(ChatWithUser(
              chat: chat,
              otherUser: userResult.valueOrNull,
            ));
          }
        }
      }

      return result;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// ==================== Chat Detail Providers ====================

/// Selected chat ID provider
final selectedChatIdProvider = StateProvider<String?>((ref) => null);

/// Selected chat provider
final selectedChatProvider = FutureProvider<ChatModel?>((ref) async {
  final chatId = ref.watch(selectedChatIdProvider);
  if (chatId == null) return null;

  final chatRepo = ref.watch(chatRepositoryProvider);
  final result = await chatRepo.getChat(chatId);
  return result.valueOrNull;
});

/// Messages stream provider for a chat
final chatMessagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, chatId) {
  final chatRepo = ref.watch(chatRepositoryProvider);
  return chatRepo.getMessages(chatId);
});

/// Typing users stream provider
final typingUsersProvider = StreamProvider.family<List<String>, String>((ref, chatId) {
  final presenceService = ref.watch(presenceServiceProvider);
  final currentUserId = ref.watch(currentUserIdProvider) ?? '';
  return presenceService.getTypingUsers(chatId, currentUserId);
});

/// User presence stream provider
final userPresenceProvider = StreamProvider.family<Map<String, dynamic>?, String>((ref, userId) {
  final presenceService = ref.watch(presenceServiceProvider);
  return presenceService.getUserPresence(userId);
});

// ==================== Helper Classes ====================

/// Combined chat and user data
class ChatWithUser {
  final ChatModel chat;
  final UserModel? otherUser;

  const ChatWithUser({
    required this.chat,
    this.otherUser,
  });

  /// Get display name
  String getDisplayName(String currentUserId) {
    if (chat.isGroup) {
      return chat.groupName ?? 'Group Chat';
    }
    return otherUser?.displayName ?? 'Unknown';
  }

  /// Get avatar URL
  String? getAvatarUrl(String currentUserId) {
    if (chat.isGroup) {
      return chat.groupPhoto;
    }
    return otherUser?.profilePhoto;
  }
}

// ==================== Chat Actions Provider ====================

/// Chat actions provider for sending messages
final chatActionsProvider = Provider<ChatActions>((ref) {
  return ChatActions(ref);
});

/// Chat actions class
class ChatActions {
  final Ref _ref;

  ChatActions(this._ref);

  /// Send a text message
  Future<void> sendMessage({
    required String chatId,
    required String text,
    String? replyToMessageId,
    String? replyToText,
    String? replyToSenderId,
  }) async {
    final chatRepo = _ref.read(chatRepositoryProvider);
    final currentUserId = _ref.read(currentUserIdProvider) ?? '';

    await chatRepo.sendMessage(
      chatId: chatId,
      senderId: currentUserId,
      text: text,
      replyToMessageId: replyToMessageId,
      replyToText: replyToText,
      replyToSenderId: replyToSenderId,
    );

    // Clear typing status
    final presenceService = _ref.read(presenceServiceProvider);
    await presenceService.clearTypingStatus(chatId, currentUserId);
  }

  /// Send typing indicator
  Future<void> setTyping(String chatId, bool isTyping) async {
    final presenceService = _ref.read(presenceServiceProvider);
    final currentUserId = _ref.read(currentUserIdProvider) ?? '';
    await presenceService.setTypingStatus(chatId, currentUserId, isTyping);
  }

  /// Mark chat as read
  Future<void> markChatAsRead(String chatId) async {
    final chatRepo = _ref.read(chatRepositoryProvider);
    final currentUserId = _ref.read(currentUserIdProvider) ?? '';
    await chatRepo.markChatAsRead(chatId, currentUserId);
  }

  /// Create individual chat
  Future<ChatModel?> createIndividualChat(String otherUserId) async {
    final chatRepo = _ref.read(chatRepositoryProvider);
    final currentUserId = _ref.read(currentUserIdProvider) ?? '';

    final result = await chatRepo.createIndividualChat(
      currentUserId,
      otherUserId,
    );

    return result.valueOrNull;
  }

  /// Delete message
  Future<void> deleteMessage(String chatId, String messageId) async {
    final chatRepo = _ref.read(chatRepositoryProvider);
    await chatRepo.deleteMessage(chatId, messageId);
  }
}

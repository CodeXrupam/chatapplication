import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart' hide FirebaseException;
import 'package:uuid/uuid.dart';
import '../../../../config/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/chat_model.dart';
import '../../../../shared/models/message_model.dart';
import '../../domain/repositories/chat_repository.dart';

/// Implementation of ChatRepository using Firebase
class ChatRepositoryImpl implements ChatRepository {
  final FirebaseService _firebaseService;
  final Uuid _uuid = const Uuid();

  ChatRepositoryImpl({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  @override
  Stream<List<ChatModel>> getChats(String userId) {
    return _firebaseService.chatsCollection
        .where('participants', arrayContains: userId)
        .orderBy('lastTimestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatModel.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<Result<ChatModel>> getChat(String chatId) async {
    try {
      final doc = await _firebaseService.chatsCollection.doc(chatId).get();
      if (!doc.exists) {
        return failure(const NotFoundFailure(message: 'Chat not found'));
      }
      return success(ChatModel.fromFirestore(doc));
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<ChatModel>> createIndividualChat(
    String currentUserId,
    String otherUserId,
  ) async {
    try {
      // Check if chat already exists
      final existingChat = await _firebaseService.chatsCollection
          .where('participants', arrayContains: currentUserId)
          .where('isGroup', isEqualTo: false)
          .get();

      for (final doc in existingChat.docs) {
        final chat = ChatModel.fromFirestore(doc);
        if (chat.participants.contains(otherUserId)) {
          return success(chat);
        }
      }

      // Create new chat
      final chatId = _uuid.v4();
      final chat = ChatModel(
        chatId: chatId,
        participants: [currentUserId, otherUserId],
        isGroup: false,
        createdAt: DateTime.now(),
      );

      await _firebaseService.chatsCollection.doc(chatId).set(chat.toMap());
      return success(chat);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<ChatModel>> createGroupChat({
    required String adminId,
    required List<String> participants,
    required String groupName,
    String? groupPhoto,
  }) async {
    try {
      final chatId = _uuid.v4();
      final allParticipants = {...participants, adminId}.toList();

      final chat = ChatModel(
        chatId: chatId,
        participants: allParticipants,
        isGroup: true,
        groupName: groupName,
        groupPhoto: groupPhoto,
        adminId: adminId,
        createdAt: DateTime.now(),
      );

      await _firebaseService.chatsCollection.doc(chatId).set(chat.toMap());
      return success(chat);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> updateGroupInfo({
    required String chatId,
    String? groupName,
    String? groupPhoto,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': DateTime.now(),
      };
      if (groupName != null) updates['groupName'] = groupName;
      if (groupPhoto != null) updates['groupPhoto'] = groupPhoto;

      await _firebaseService.chatsCollection.doc(chatId).update(updates);
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> addGroupParticipants(
    String chatId,
    List<String> userIds,
  ) async {
    try {
      await _firebaseService.chatsCollection.doc(chatId).update({
        'participants': FieldValue.arrayUnion(userIds),
        'updatedAt': DateTime.now(),
      });
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> removeGroupParticipant(
    String chatId,
    String userId,
  ) async {
    try {
      await _firebaseService.chatsCollection.doc(chatId).update({
        'participants': FieldValue.arrayRemove([userId]),
        'updatedAt': DateTime.now(),
      });
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> leaveGroup(String chatId, String userId) async {
    return removeGroupParticipant(chatId, userId);
  }

  @override
  Future<Result<void>> deleteChat(String chatId) async {
    try {
      // Delete all messages first
      final messages = await _firebaseService
          .messagesCollection(chatId)
          .get();

      final batch = _firebaseService.batch;
      for (final doc in messages.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Delete chat
      await _firebaseService.chatsCollection.doc(chatId).delete();
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> markChatAsRead(String chatId, String userId) async {
    try {
      await _firebaseService.chatsCollection.doc(chatId).update({
        'unreadCount.$userId': 0,
        'readReceipts.$userId': DateTime.now(),
      });
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Stream<List<MessageModel>> getMessages(
    String chatId, {
    int limit = 20,
    String? lastMessageId,
  }) {
    Query<Map<String, dynamic>> query = _firebaseService
        .messagesCollection(chatId)
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (lastMessageId != null) {
      // For pagination, we need to get the document first
      // This is simplified - in production, you'd cache the last document
      query = query.startAfter([lastMessageId]);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .toList()          .reversed
          .toList();
    });
  }

  @override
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
  }) async {
    try {
      final messageId = _uuid.v4();
      final now = DateTime.now();

      final message = MessageModel(
        messageId: messageId,
        chatId: chatId,
        senderId: senderId,
        text: text,
        type: type,
        mediaUrl: mediaUrl,
        mediaName: mediaName,
        mediaSize: mediaSize,
        timestamp: now,
        replyToMessageId: replyToMessageId,
        replyToText: replyToText,
        replyToSenderId: replyToSenderId,
      );

      // Use batch to update both message and chat
      final batch = _firebaseService.batch;

      // Add message
      final messageRef =
          _firebaseService.messagesCollection(chatId).doc(messageId);
      batch.set(messageRef, message.toMap());

      // Update chat last message
      final chatRef = _firebaseService.chatsCollection.doc(chatId);
      batch.update(chatRef, {
        'lastMessage': type == MessageType.text ? text : '[${type.name}]',
        'lastMessageSenderId': senderId,
        'lastTimestamp': now,
        'lastMessageType': type.name,
        'updatedAt': now,
      });

      // Increment unread count for other participants
      final chatDoc = await chatRef.get();
      final chat = ChatModel.fromFirestore(chatDoc);
      for (final participant in chat.participants) {
        if (participant != senderId) {
          batch.update(chatRef, {
            'unreadCount.$participant': FieldValue.increment(1),
          });
        }
      }

      await batch.commit();
      return success(message);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> deleteMessage(String chatId, String messageId) async {
    try {
      await _firebaseService
          .messagesCollection(chatId)
          .doc(messageId)
          .update({'isDeleted': true});
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> markMessageAsRead(
    String chatId,
    String messageId,
    String userId,
  ) async {
    try {
      await _firebaseService
          .messagesCollection(chatId)
          .doc(messageId)
          .update({
        'isRead': true,
        'readBy.$userId': DateTime.now(),
      });
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> markMessageAsDelivered(
    String chatId,
    String messageId,
    String userId,
  ) async {
    try {
      await _firebaseService
          .messagesCollection(chatId)
          .doc(messageId)
          .update({
        'isDelivered': true,
        'deliveredTo.$userId': DateTime.now(),
      });
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<String>> uploadMedia({
    required String chatId,
    required String messageId,
    required String filePath,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return failure(const NotFoundFailure(message: 'File not found'));
      }

      final ref = _firebaseService.mediaRef(chatId, messageId, fileName);

      final uploadTask = ref.putFile(file);

      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((snapshot) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return success(downloadUrl);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  Failure _handleError(dynamic error) {
    if (error is FirebaseException) {
      return ServerFailure(
        message: error.message ?? 'Firebase error',
        code: error.code,
      );
    } else if (error is NetworkException) {
      return const NetworkFailure();
    } else if (error is NotFoundException) {
      return const NotFoundFailure();
    } else if (error is PermissionDeniedException) {
      return const PermissionDeniedFailure();
    } else {
      return UnknownFailure(message: error.toString());
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../config/constants.dart';

/// Message type enum
enum MessageType {
  text,
  image,
  video,
  voice,
  file,
  location,
  contact,
}

/// Message model representing a chat message
class MessageModel extends Equatable {
  final String messageId;
  final String chatId;
  final String senderId;
  final String? text;
  final MessageType type;
  final String? mediaUrl;
  final String? mediaName;
  final int? mediaSize;
  final DateTime timestamp;
  final bool isRead;
  final bool isDelivered;
  final Map<String, DateTime>? readBy;
  final Map<String, DateTime>? deliveredTo;
  final String? replyToMessageId;
  final String? replyToText;
  final String? replyToSenderId;
  final DateTime? editedAt;
  final bool isDeleted;

  const MessageModel({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    this.text,
    this.type = MessageType.text,
    this.mediaUrl,
    this.mediaName,
    this.mediaSize,
    required this.timestamp,
    this.isRead = false,
    this.isDelivered = false,
    this.readBy,
    this.deliveredTo,
    this.replyToMessageId,
    this.replyToText,
    this.replyToSenderId,
    this.editedAt,
    this.isDeleted = false,
  });

  /// Create a copy with updated fields
  MessageModel copyWith({
    String? messageId,
    String? chatId,
    String? senderId,
    String? text,
    MessageType? type,
    String? mediaUrl,
    String? mediaName,
    int? mediaSize,
    DateTime? timestamp,
    bool? isRead,
    bool? isDelivered,
    Map<String, DateTime>? readBy,
    Map<String, DateTime>? deliveredTo,
    String? replyToMessageId,
    String? replyToText,
    String? replyToSenderId,
    DateTime? editedAt,
    bool? isDeleted,
  }) {
    return MessageModel(
      messageId: messageId ?? this.messageId,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      type: type ?? this.type,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaName: mediaName ?? this.mediaName,
      mediaSize: mediaSize ?? this.mediaSize,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      isDelivered: isDelivered ?? this.isDelivered,
      readBy: readBy ?? this.readBy,
      deliveredTo: deliveredTo ?? this.deliveredTo,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      replyToText: replyToText ?? this.replyToText,
      replyToSenderId: replyToSenderId ?? this.replyToSenderId,
      editedAt: editedAt ?? this.editedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'text': text,
      'type': type.name,
      'mediaUrl': mediaUrl,
      'mediaName': mediaName,
      'mediaSize': mediaSize,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'isDelivered': isDelivered,
      'readBy': readBy?.map(
        (key, value) => MapEntry(key, Timestamp.fromDate(value)),
      ),
      'deliveredTo': deliveredTo?.map(
        (key, value) => MapEntry(key, Timestamp.fromDate(value)),
      ),
      'replyToMessageId': replyToMessageId,
      'replyToText': replyToText,
      'replyToSenderId': replyToSenderId,
      'editedAt': editedAt != null ? Timestamp.fromDate(editedAt!) : null,
      'isDeleted': isDeleted,
    };
  }

  /// Create from Firestore document
  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      messageId: map['messageId'] as String? ?? '',
      chatId: map['chatId'] as String,
      senderId: map['senderId'] as String,
      text: map['text'] as String?,
      type: MessageType.values.byName(map['type'] as String? ?? 'text'),
      mediaUrl: map['mediaUrl'] as String?,
      mediaName: map['mediaName'] as String?,
      mediaSize: map['mediaSize'] as int?,
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      isRead: map['isRead'] as bool? ?? false,
      isDelivered: map['isDelivered'] as bool? ?? false,
      readBy: map['readBy'] != null
          ? (map['readBy'] as Map<String, dynamic>).map(
              (key, value) =>
                  MapEntry(key, (value as Timestamp).toDate()),
            )
          : null,
      deliveredTo: map['deliveredTo'] != null
          ? (map['deliveredTo'] as Map<String, dynamic>).map(
              (key, value) =>
                  MapEntry(key, (value as Timestamp).toDate()),
            )
          : null,
      replyToMessageId: map['replyToMessageId'] as String?,
      replyToText: map['replyToText'] as String?,
      replyToSenderId: map['replyToSenderId'] as String?,
      editedAt: map['editedAt'] != null
          ? (map['editedAt'] as Timestamp).toDate()
          : null,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  /// Create from Firestore document snapshot
  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel.fromMap({...data, 'messageId': doc.id});
  }

  /// Check if message has media
  bool get hasMedia =>
      type == MessageType.image ||
      type == MessageType.video ||
      type == MessageType.voice ||
      type == MessageType.file;

  /// Check if message is a reply
  bool get isReply => replyToMessageId != null;

  /// Get display text (handles deleted messages)
  String get displayText {
    if (isDeleted) return 'This message was deleted';
    return text ?? '';
  }

  /// Mark as read by a user
  MessageModel markAsRead(String userId) {
    final now = DateTime.now();
    final newReadBy = {...?readBy, userId: now};
    return copyWith(
      isRead: true,
      readBy: newReadBy,
    );
  }

  /// Mark as delivered to a user
  MessageModel markAsDelivered(String userId) {
    final now = DateTime.now();
    final newDeliveredTo = {...?deliveredTo, userId: now};
    return copyWith(
      isDelivered: true,
      deliveredTo: newDeliveredTo,
    );
  }

  @override
  List<Object?> get props => [
        messageId,
        chatId,
        senderId,
        text,
        type,
        mediaUrl,
        mediaName,
        mediaSize,
        timestamp,
        isRead,
        isDelivered,
        readBy,
        deliveredTo,
        replyToMessageId,
        replyToText,
        replyToSenderId,
        editedAt,
        isDeleted,
      ];

  @override
  String toString() =>
      'MessageModel(messageId: $messageId, type: $type, chatId: $chatId)';
}


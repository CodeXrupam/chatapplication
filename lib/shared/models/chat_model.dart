import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../config/constants.dart';
import 'message_model.dart' show MessageType;

/// Chat model representing a conversation
class ChatModel extends Equatable {
  final String chatId;
  final List<String> participants;
  final String? lastMessage;
  final String? lastMessageSenderId;
  final DateTime? lastTimestamp;
  final MessageType? lastMessageType;
  final bool isGroup;
  final String? groupName;
  final String? groupPhoto;
  final String? adminId;
  final Map<String, int>? unreadCount;
  final Map<String, DateTime>? readReceipts;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ChatModel({
    required this.chatId,
    required this.participants,
    this.lastMessage,
    this.lastMessageSenderId,
    this.lastTimestamp,
    this.lastMessageType,
    this.isGroup = false,
    this.groupName,
    this.groupPhoto,
    this.adminId,
    this.unreadCount,
    this.readReceipts,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create a copy with updated fields
  ChatModel copyWith({
    String? chatId,
    List<String>? participants,
    String? lastMessage,
    String? lastMessageSenderId,
    DateTime? lastTimestamp,
    MessageType? lastMessageType,
    bool? isGroup,
    String? groupName,
    String? groupPhoto,
    String? adminId,
    Map<String, int>? unreadCount,
    Map<String, DateTime>? readReceipts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatModel(
      chatId: chatId ?? this.chatId,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      lastTimestamp: lastTimestamp ?? this.lastTimestamp,
      lastMessageType: lastMessageType ?? this.lastMessageType,
      isGroup: isGroup ?? this.isGroup,
      groupName: groupName ?? this.groupName,
      groupPhoto: groupPhoto ?? this.groupPhoto,
      adminId: adminId ?? this.adminId,
      unreadCount: unreadCount ?? this.unreadCount,
      readReceipts: readReceipts ?? this.readReceipts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageSenderId': lastMessageSenderId,
      'lastTimestamp':
          lastTimestamp != null ? Timestamp.fromDate(lastTimestamp!) : null,
      'lastMessageType': lastMessageType?.name,
      'isGroup': isGroup,
      'groupName': groupName,
      'groupPhoto': groupPhoto,
      'adminId': adminId,
      'unreadCount': unreadCount,
      'readReceipts': readReceipts?.map(
        (key, value) => MapEntry(key, Timestamp.fromDate(value)),
      ),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Create from Firestore document
  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      chatId: map['chatId'] as String? ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      lastMessage: map['lastMessage'] as String?,
      lastMessageSenderId: map['lastMessageSenderId'] as String?,
      lastTimestamp: map['lastTimestamp'] != null
          ? (map['lastTimestamp'] as Timestamp).toDate()
          : null,
      lastMessageType: map['lastMessageType'] != null
          ? MessageType.values.byName(map['lastMessageType'] as String)
          : null,
      isGroup: map['isGroup'] as bool? ?? false,
      groupName: map['groupName'] as String?,
      groupPhoto: map['groupPhoto'] as String?,
      adminId: map['adminId'] as String?,
      unreadCount: map['unreadCount'] != null
          ? Map<String, int>.from(map['unreadCount'])
          : null,
      readReceipts: map['readReceipts'] != null
          ? (map['readReceipts'] as Map<String, dynamic>).map(
              (key, value) =>
                  MapEntry(key, (value as Timestamp).toDate()),
            )
          : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Create from Firestore document snapshot
  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatModel.fromMap({...data, 'chatId': doc.id});
  }

  /// Get chat name for display
  String getChatName(String currentUserId) {
    if (isGroup) {
      return groupName ?? 'Group Chat';
    }
    // For individual chats, return empty - caller should resolve from other user
    return '';
  }

  /// Get other participant ID (for individual chats)
  String? getOtherParticipantId(String currentUserId) {
    if (isGroup) return null;
    return participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  /// Get unread count for a specific user
  int getUnreadCount(String userId) {
    return unreadCount?[userId] ?? 0;
  }

  /// Check if user has read the last message
  bool hasRead(String userId) {
    if (readReceipts == null || lastTimestamp == null) return false;
    final readTime = readReceipts![userId];
    if (readTime == null) return false;
    return readTime.isAfter(lastTimestamp!) || readTime == lastTimestamp;
  }

  @override
  List<Object?> get props => [
        chatId,
        participants,
        lastMessage,
        lastMessageSenderId,
        lastTimestamp,
        lastMessageType,
        isGroup,
        groupName,
        groupPhoto,
        adminId,
        unreadCount,
        readReceipts,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() =>
      'ChatModel(chatId: $chatId, isGroup: $isGroup, participants: $participants)';
}

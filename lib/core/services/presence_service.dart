import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:logger/logger.dart';
import '../../config/constants.dart';
import 'firebase_service.dart';

/// Service for managing user online presence and typing status
class PresenceService {
  final FirebaseService _firebaseService;
  final Logger _logger = Logger();

  StreamSubscription<DatabaseEvent>? _presenceSubscription;
  Timer? _typingTimer;

  PresenceService({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  /// Initialize presence for a user
  Future<void> initializePresence(String userId) async {
    try {
      final presenceRef = _firebaseService.presenceRef(userId);
      final database = _firebaseService.database;

      // Set up onDisconnect to mark user offline
      await presenceRef.onDisconnect().update({
        'isOnline': false,
        'lastSeen': ServerValue.timestamp,
      });

      // Mark user as online
      await presenceRef.set({
        'isOnline': true,
        'lastSeen': ServerValue.timestamp,
      });

      _logger.i('Presence initialized for user: $userId');
    } catch (e) {
      _logger.e('Error initializing presence: $e');
    }
  }

  /// Update user presence manually
  Future<void> updatePresence(String userId, bool isOnline) async {
    try {
      final presenceRef = _firebaseService.presenceRef(userId);
      await presenceRef.update({
        'isOnline': isOnline,
        'lastSeen': ServerValue.timestamp,
      });
    } catch (e) {
      _logger.e('Error updating presence: $e');
    }
  }

  /// Mark user as offline (call on logout/app close)
  Future<void> setOffline(String userId) async {
    try {
      final presenceRef = _firebaseService.presenceRef(userId);
      await presenceRef.update({
        'isOnline': false,
        'lastSeen': ServerValue.timestamp,
      });

      // Cancel onDisconnect handler
      await presenceRef.onDisconnect().cancel();

      _logger.i('User marked as offline: $userId');
    } catch (e) {
      _logger.e('Error setting offline: $e');
    }
  }

  /// Stream user presence status
  Stream<Map<String, dynamic>?> getUserPresence(String userId) {
    return _firebaseService
        .presenceRef(userId)
        .onValue
        .map((event) => event.snapshot.value as Map<String, dynamic>?);
  }

  /// Get user presence once
  Future<Map<String, dynamic>?> getUserPresenceOnce(String userId) async {
    final snapshot = await _firebaseService.presenceRef(userId).get();
    return snapshot.value as Map<String, dynamic>?;
  }

  // ==================== Typing Indicators ====================

  /// Set typing status for a chat
  Future<void> setTypingStatus(
    String chatId,
    String userId,
    bool isTyping,
  ) async {
    try {
      final typingRef = _firebaseService.typingRef(chatId, userId);

      if (isTyping) {
        await typingRef.set({
          'isTyping': true,
          'timestamp': ServerValue.timestamp,
        });

        // Auto-clear typing status after delay
        _typingTimer?.cancel();
        _typingTimer = Timer(AppConstants.typingDebounce * 3, () {
          clearTypingStatus(chatId, userId);
        });
      } else {
        await clearTypingStatus(chatId, userId);
      }
    } catch (e) {
      _logger.e('Error setting typing status: $e');
    }
  }

  /// Clear typing status
  Future<void> clearTypingStatus(String chatId, String userId) async {
    try {
      final typingRef = _firebaseService.typingRef(chatId, userId);
      await typingRef.remove();
      _typingTimer?.cancel();
    } catch (e) {
      _logger.e('Error clearing typing status: $e');
    }
  }

  /// Stream typing users for a chat
  Stream<List<String>> getTypingUsers(String chatId, String currentUserId) {
    return _firebaseService
        .chatTypingRef(chatId)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];

      final typingData = event.snapshot.value as Map<dynamic, dynamic>;
      final typingUsers = <String>[];

      typingData.forEach((userId, data) {
        if (userId != currentUserId) {
          final typingInfo = data as Map<dynamic, dynamic>;
          if (typingInfo['isTyping'] == true) {
            typingUsers.add(userId.toString());
          }
        }
      });

      return typingUsers;
    });
  }

  /// Dispose resources
  void dispose() {
    _presenceSubscription?.cancel();
    _typingTimer?.cancel();
  }
}

/// Model for user presence data
class UserPresence {
  final bool isOnline;
  final DateTime? lastSeen;

  const UserPresence({
    required this.isOnline,
    this.lastSeen,
  });

  factory UserPresence.fromMap(Map<String, dynamic> map) {
    return UserPresence(
      isOnline: map['isOnline'] as bool? ?? false,
      lastSeen: map['lastSeen'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastSeen'] as int)
          : null,
    );
  }

  @override
  String toString() => 'UserPresence(isOnline: $isOnline, lastSeen: $lastSeen)';
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart' hide Transaction;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logger/logger.dart';
import '../../config/constants.dart';

/// Centralized Firebase service for all Firebase operations
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final Logger _logger = Logger();

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Getters for Firebase instances
  FirebaseFirestore get firestore => _firestore;
  FirebaseDatabase get database => _database;
  FirebaseStorage get storage => _storage;
  FirebaseMessaging get messaging => _messaging;

  /// Initialize Firebase settings
  Future<void> initialize() async {
    // Configure Firestore settings
    _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    // Configure Realtime Database
    _database.setPersistenceEnabled(true);
    _database.setPersistenceCacheSizeBytes(10000000); // 10MB

    _logger.i('Firebase Service initialized');
  }

  // ==================== Firestore References ====================

  /// Users collection reference
  CollectionReference<Map<String, dynamic>> get usersCollection =>
      _firestore.collection(AppConstants.usersCollection);

  /// Chats collection reference
  CollectionReference<Map<String, dynamic>> get chatsCollection =>
      _firestore.collection(AppConstants.chatsCollection);

  /// Messages subcollection reference for a chat
  CollectionReference<Map<String, dynamic>> messagesCollection(String chatId) =>
      _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection);

  // ==================== Realtime Database References ====================

  /// Presence reference for a user
  DatabaseReference presenceRef(String userId) =>
      _database.ref().child(AppConstants.presencePath).child(userId);

  /// Typing status reference
  DatabaseReference typingRef(String chatId, String userId) =>
      _database
          .ref()
          .child(AppConstants.typingPath)
          .child(chatId)
          .child(userId);

  /// Typing status for a chat (all users)
  DatabaseReference chatTypingRef(String chatId) =>
      _database.ref().child(AppConstants.typingPath).child(chatId);

  // ==================== Storage References ====================

  /// Profile photos storage reference
  Reference get profilePhotosRef =>
      _storage.ref().child(AppConstants.profilePhotosPath);

  /// Chat media storage reference
  Reference chatMediaRef(String chatId) =>
      _storage.ref().child(AppConstants.chatMediaPath).child(chatId);

  /// Get profile photo reference for a user
  Reference profilePhotoRef(String userId, {String? fileName}) {
    final name = fileName ?? '$userId.jpg';
    return profilePhotosRef.child(name);
  }

  /// Get chat media reference
  Reference mediaRef(String chatId, String messageId, String fileName) {
    return chatMediaRef(chatId).child(messageId).child(fileName);
  }

  // ==================== Batch Operations ====================

  /// Create a batch for atomic operations
  WriteBatch get batch => _firestore.batch();

  /// Run a transaction
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction) transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
  }) {
    return _firestore.runTransaction(
      transactionHandler,
      timeout: timeout,
    );
  }

  // ==================== Utility Methods ====================

  /// Generate a new document ID
  String generateId() => _firestore.collection('temp').doc().id;

  /// Get server timestamp
  FieldValue get serverTimestamp => FieldValue.serverTimestamp();

  /// Create a timestamp from DateTime
  Timestamp timestampFromDate(DateTime date) => Timestamp.fromDate(date);

  /// Enable network
  Future<void> enableNetwork() => _firestore.enableNetwork();

  /// Disable network
  Future<void> disableNetwork() => _firestore.disableNetwork();

  /// Clear persistence
  Future<void> clearPersistence() => _firestore.clearPersistence();

  /// Wait for pending writes
  Future<void> waitForPendingWrites() => _firestore.waitForPendingWrites();
}

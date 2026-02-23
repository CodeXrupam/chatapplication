/// App-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Univers Chat';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesCollection = 'messages';

  // Firebase Realtime Database Paths
  static const String presencePath = 'presence';
  static const String typingPath = 'typing';

  // Storage Paths
  static const String profilePhotosPath = 'profile_photos';
  static const String chatMediaPath = 'chat_media';

  // Pagination
  static const int messagesPerPage = 20;
  static const int chatsPerPage = 20;

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Debounce delays
  static const Duration typingDebounce = Duration(milliseconds: 500);
  static const Duration searchDebounce = Duration(milliseconds: 300);

  // Animation durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Max file sizes (in bytes)
  static const int maxImageSize = 10 * 1024 * 1024; // 10MB
  static const int maxVideoSize = 50 * 1024 * 1024; // 50MB
  static const int maxFileSize = 25 * 1024 * 1024; // 25MB

  // Cache durations
  static const Duration imageCacheDuration = Duration(days: 7);
  static const Duration chatCacheDuration = Duration(days: 30);
}

/// Chat types
enum ChatType {
  individual,
  group,
}

/// User online status
enum UserStatus {
  online,
  offline,
  typing,
  lastSeen,
}

/// Permission types for group chats
enum GroupPermission {
  admin,
  member,
}

/// Error codes
class ErrorCodes {
  ErrorCodes._();

  static const String unknown = 'UNKNOWN_ERROR';
  static const String network = 'NETWORK_ERROR';
  static const String server = 'SERVER_ERROR';
  static const String notFound = 'NOT_FOUND';
  static const String unauthorized = 'UNAUTHORIZED';
  static const String forbidden = 'FORBIDDEN';
  static const String invalidInput = 'INVALID_INPUT';
  static const String timeout = 'TIMEOUT_ERROR';
  static const String cancelled = 'CANCELLED';
  static const String alreadyExists = 'ALREADY_EXISTS';
}

/// Shared Preferences Keys
class PrefKeys {
  PrefKeys._();

  static const String currentUserId = 'current_user_id';
  static const String currentUserPhone = 'current_user_phone';
  static const String fcmToken = 'fcm_token';
  static const String themeMode = 'theme_mode';
  static const String language = 'language';
  static const String lastSyncTime = 'last_sync_time';
  static const String cachedContacts = 'cached_contacts';
}

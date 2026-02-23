import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';

/// Repository interface for user operations
abstract class UserRepository {
  /// Get user by ID
  Future<Result<UserModel>> getUser(String userId);

  /// Stream user data for real-time updates
  Stream<UserModel?> getUserStream(String userId);

  /// Get multiple users by their IDs
  Future<Result<List<UserModel>>> getUsersByIds(List<String> userIds);

  /// Create a new user
  Future<Result<UserModel>> createUser({
    required String userId,
    required String phoneNumber,
    String? name,
    String? profilePhoto,
    String? about,
  });

  /// Update user profile
  Future<Result<UserModel>> updateUser({
    required String userId,
    String? name,
    String? profilePhoto,
    String? about,
    String? fcmToken,
    bool? isOnline,
  });

  /// Get user by phone number
  Future<Result<UserModel?>> getUserByPhoneNumber(String phoneNumber);

  /// Search users by phone numbers (for contact matching)
  Future<Result<List<UserModel>>> searchUsersByPhoneNumbers(
    List<String> phoneNumbers,
  );

  /// Update FCM token
  Future<Result<void>> updateFcmToken(String userId, String token);

  /// Delete user
  Future<Result<void>> deleteUser(String userId);
}

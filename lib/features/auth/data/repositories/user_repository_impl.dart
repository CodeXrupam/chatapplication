import 'package:cloud_firestore/cloud_firestore.dart' hide FirebaseException;
import '../../../../config/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/user_model.dart';
import '../../domain/repositories/user_repository.dart';

/// Implementation of UserRepository using Firebase
class UserRepositoryImpl implements UserRepository {
  final FirebaseService _firebaseService;

  UserRepositoryImpl({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  @override
  Future<Result<UserModel>> getUser(String userId) async {
    try {
      final doc = await _firebaseService.usersCollection.doc(userId).get();
      if (!doc.exists) {
        return failure(const NotFoundFailure(message: 'User not found'));
      }
      return success(UserModel.fromFirestore(doc));
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Stream<UserModel?> getUserStream(String userId) {
    return _firebaseService.usersCollection
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  @override
  Future<Result<List<UserModel>>> getUsersByIds(List<String> userIds) async {
    try {
      if (userIds.isEmpty) return success([]);

      // Firestore limits 'in' queries to 10 items
      final chunks = <List<String>>[];
      for (var i = 0; i < userIds.length; i += 10) {
        chunks.add(
          userIds.sublist(i, i + 10 > userIds.length ? userIds.length : i + 10),
        );
      }

      final users = <UserModel>[];
      for (final chunk in chunks) {
        final snapshot = await _firebaseService.usersCollection
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        users.addAll(
          snapshot.docs.map((doc) => UserModel.fromFirestore(doc)),
        );
      }

      return success(users);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<UserModel>> createUser({
    required String userId,
    required String phoneNumber,
    String? name,
    String? profilePhoto,
    String? about,
  }) async {
    try {
      final now = DateTime.now();
      final user = UserModel(
        uid: userId,
        phoneNumber: phoneNumber,
        name: name,
        profilePhoto: profilePhoto,
        about: about,
        createdAt: now,
        updatedAt: now,
      );

      await _firebaseService.usersCollection.doc(userId).set(user.toMap());
      return success(user);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<UserModel>> updateUser({
    required String userId,
    String? name,
    String? profilePhoto,
    String? about,
    String? fcmToken,
    bool? isOnline,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': DateTime.now(),
      };

      if (name != null) updates['name'] = name;
      if (profilePhoto != null) updates['profilePhoto'] = profilePhoto;
      if (about != null) updates['about'] = about;
      if (fcmToken != null) updates['fcmToken'] = fcmToken;
      if (isOnline != null) updates['isOnline'] = isOnline;

      await _firebaseService.usersCollection.doc(userId).update(updates);

      // Get updated user
      final result = await getUser(userId);
      return result;
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<UserModel?>> getUserByPhoneNumber(String phoneNumber) async {
    try {
      final snapshot = await _firebaseService.usersCollection
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return success(null);
      }

      return success(UserModel.fromFirestore(snapshot.docs.first));
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<List<UserModel>>> searchUsersByPhoneNumbers(
    List<String> phoneNumbers,
  ) async {
    try {
      if (phoneNumbers.isEmpty) return success([]);

      // Firestore limits 'in' queries to 10 items
      final chunks = <List<String>>[];
      for (var i = 0; i < phoneNumbers.length; i += 10) {
        chunks.add(
          phoneNumbers.sublist(
            i,
            i + 10 > phoneNumbers.length ? phoneNumbers.length : i + 10,
          ),
        );
      }

      final users = <UserModel>[];
      for (final chunk in chunks) {
        final snapshot = await _firebaseService.usersCollection
            .where('phoneNumber', whereIn: chunk)
            .get();
        users.addAll(
          snapshot.docs.map((doc) => UserModel.fromFirestore(doc)),
        );
      }

      return success(users);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> updateFcmToken(String userId, String token) async {
    try {
      await _firebaseService.usersCollection.doc(userId).update({
        'fcmToken': token,
        'updatedAt': DateTime.now(),
      });
      return success(null);
    } catch (e) {
      return failure(_handleError(e));
    }
  }

  @override
  Future<Result<void>> deleteUser(String userId) async {
    try {
      await _firebaseService.usersCollection.doc(userId).delete();
      return success(null);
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

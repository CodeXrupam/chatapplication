import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/utils/result.dart';

/// Repository interface for authentication operations
abstract class AuthRepository {
  /// Stream of auth state changes
  Stream<User?> get authStateChanges;

  /// Get current user
  User? get currentUser;

  /// Sign in with email and password
  Future<Result<User?>> signInWithEmail(String email, String password);

  /// Sign up with email and password
  Future<Result<User?>> signUpWithEmail(
    String email,
    String password,
    String name,
  );

  /// Sign in with Google
  Future<Result<User?>> signInWithGoogle();

  /// Sign out
  Future<Result<void>> signOut();

  /// Send password reset email
  Future<Result<void>> sendPasswordResetEmail(String email);

  /// Update user profile
  Future<Result<void>> updateProfile({String? displayName, String? photoURL});
}

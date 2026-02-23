import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementation of AuthRepository using Firebase Auth
class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthRepositoryImpl({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Future<Result<User?>> signInWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return success(credential.user);
    } on FirebaseAuthException catch (e) {
      return failure(_handleAuthError(e));
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<User?>> signUpWithEmail(
    String email,
    String password,
    String name,
  ) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await credential.user?.updateDisplayName(name);

      return success(credential.user);
    } on FirebaseAuthException catch (e) {
      return failure(_handleAuthError(e));
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<User?>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return failure(const AuthFailure(message: 'Google sign in cancelled'));
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      return success(userCredential.user);
    } on FirebaseAuthException catch (e) {
      return failure(_handleAuthError(e));
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
      return success(null);
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return success(null);
    } on FirebaseAuthException catch (e) {
      return failure(_handleAuthError(e));
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return failure(const AuthFailure(message: 'No user logged in'));
      }

      await user.updateDisplayName(displayName);
      await user.updatePhotoURL(photoURL);

      return success(null);
    } on FirebaseAuthException catch (e) {
      return failure(_handleAuthError(e));
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  Failure _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return const AuthFailure(message: 'No user found with this email');
      case 'wrong-password':
        return const AuthFailure(message: 'Incorrect password');
      case 'email-already-in-use':
        return const AuthFailure(message: 'Email is already registered');
      case 'invalid-email':
        return const AuthFailure(message: 'Invalid email address');
      case 'weak-password':
        return const AuthFailure(message: 'Password is too weak');
      case 'user-disabled':
        return const AuthFailure(message: 'User account is disabled');
      case 'too-many-requests':
        return const AuthFailure(
            message: 'Too many attempts. Please try again later');
      case 'operation-not-allowed':
        return const AuthFailure(message: 'Operation not allowed');
      default:
        return AuthFailure(message: e.message ?? 'Authentication failed');
    }
  }
}

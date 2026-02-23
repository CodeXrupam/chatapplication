import '../../../../core/utils/result.dart';
import '../../../../shared/models/contact_model.dart';

/// Repository interface for contact operations
abstract class ContactRepository {
  /// Request contacts permission
  Future<Result<bool>> requestPermission();

  /// Check if contacts permission is granted
  Future<Result<bool>> checkPermission();

  /// Sync contacts with Firestore users
  Future<Result<ContactSyncResult>> syncContacts();

  /// Get cached contacts
  Future<Result<ContactSyncResult>> getCachedContacts();

  /// Get only registered contacts (who use the app)
  Future<Result<List<ContactModel>>> getRegisteredContacts();

  /// Find contact by phone number
  Future<Result<ContactModel?>> findContactByPhoneNumber(String phoneNumber);
}

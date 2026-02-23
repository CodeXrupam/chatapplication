import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/contact_model.dart';
import '../../../auth/domain/repositories/user_repository.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../data/repositories/contact_repository_impl.dart';
import '../../domain/repositories/contact_repository.dart';

// ==================== Repository Provider ====================

/// Contact repository provider
final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return ContactRepositoryImpl(userRepository: userRepo);
});

// ==================== Permission Provider ====================

/// Contacts permission status provider
final contactsPermissionProvider = StateNotifierProvider<ContactsPermissionNotifier, AsyncValue<bool>>((ref) {
  return ContactsPermissionNotifier(ref);
});

class ContactsPermissionNotifier extends StateNotifier<AsyncValue<bool>> {
  final Ref ref;

  ContactsPermissionNotifier(this.ref) : super(const AsyncLoading()) {
    _init();
  }

  Future<void> _init() async {
    final contactRepo = ref.read(contactRepositoryProvider);
    final result = await contactRepo.checkPermission();
    state = AsyncData(result.valueOrNull ?? false);
  }

  Future<void> requestPermission() async {
    state = const AsyncLoading();
    final contactRepo = ref.read(contactRepositoryProvider);
    final result = await contactRepo.requestPermission();
    state = AsyncData(result.valueOrNull ?? false);
  }
}

// ==================== Contacts Sync Provider ====================

/// Contact sync result provider
final contactSyncProvider = StateNotifierProvider<ContactSyncNotifier, AsyncValue<ContactSyncResult?>>((ref) {
  return ContactSyncNotifier(ref);
});

class ContactSyncNotifier extends StateNotifier<AsyncValue<ContactSyncResult?>> {
  final Ref ref;

  ContactSyncNotifier(this.ref) : super(const AsyncLoading()) {
    _init();
  }

  Future<void> _init() async {
    final contactRepo = ref.read(contactRepositoryProvider);
    final cachedResult = await contactRepo.getCachedContacts();

    if (cachedResult.isSuccess) {
      state = AsyncData(cachedResult.valueOrNull);
    } else {
      state = const AsyncData(null);
    }
  }

  Future<void> syncContacts() async {
    state = const AsyncLoading();
    final contactRepo = ref.read(contactRepositoryProvider);
    final result = await contactRepo.syncContacts();

    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (syncResult) => AsyncData(syncResult),
    );
  }
}

// ==================== Registered Contacts Provider ====================

/// Registered contacts provider (users who have the app)
final registeredContactsProvider = Provider<AsyncValue<List<ContactModel>>>((ref) {
  final syncState = ref.watch(contactSyncProvider);
  return syncState.when(
    data: (syncResult) => AsyncData(syncResult?.registeredContacts ?? []),
    loading: () => const AsyncLoading(),
    error: (err, stack) => AsyncError(err, stack),
  );
});

/// Unregistered contacts provider
final unregisteredContactsProvider = Provider<AsyncValue<List<ContactModel>>>((ref) {
  final syncState = ref.watch(contactSyncProvider);
  return syncState.when(
    data: (syncResult) => AsyncData(syncResult?.unregisteredContacts ?? []),
    loading: () => const AsyncLoading(),
    error: (err, stack) => AsyncError(err, stack),
  );
});

// ==================== Contact Search Provider ====================

/// Contact search query provider
final contactSearchQueryProvider = StateProvider<String>((ref) => '');

/// Filtered registered contacts provider
final filteredRegisteredContactsProvider = Provider<AsyncValue<List<ContactModel>>>((ref) {
  final query = ref.watch(contactSearchQueryProvider).toLowerCase();
  final contactsAsync = ref.watch(registeredContactsProvider);
  
  return contactsAsync.when(
    data: (contacts) {
      if (query.isEmpty) return AsyncData(contacts);
      final filtered = contacts.where((contact) {
        return contact.displayName.toLowerCase().contains(query) ||
            contact.phoneNumbers.any((phone) => phone.contains(query));
      }).toList();
      return AsyncData(filtered);
    },
    loading: () => const AsyncLoading(),
    error: (err, stack) => AsyncError(err, stack),
  );
});

// ==================== Contact Actions Provider ====================

/// Contact actions provider
final contactActionsProvider = Provider<ContactActions>((ref) {
  return ContactActions(ref);
});

/// Contact actions class
class ContactActions {
  final Ref _ref;

  ContactActions(this._ref);

  /// Refresh contacts
  Future<void> refreshContacts() async {
    await _ref.read(contactSyncProvider.notifier).syncContacts();
  }

  /// Request permission
  Future<void> requestPermission() async {
    await _ref.read(contactsPermissionProvider.notifier).requestPermission();
  }

  /// Search contacts
  void search(String query) {
    _ref.read(contactSearchQueryProvider.notifier).state = query;
  }

  /// Clear search
  void clearSearch() {
    _ref.read(contactSearchQueryProvider.notifier).state = '';
  }
}

import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/models/contact_model.dart';
import '../../../auth/domain/repositories/user_repository.dart';
import '../../domain/repositories/contact_repository.dart';

/// Implementation of ContactRepository
class ContactRepositoryImpl implements ContactRepository {
  final UserRepository _userRepository;
  static const MethodChannel _channel = MethodChannel(
    'com.example.univers_chat/contacts',
  );

  ContactRepositoryImpl({required UserRepository userRepository})
      : _userRepository = userRepository;

  @override
  Future<Result<bool>> requestPermission() async {
    try {
      final status = await Permission.contacts.request();
      return success(status.isGranted);
    } catch (e) {
      return failure(PermissionDeniedFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> checkPermission() async {
    try {
      final status = await Permission.contacts.status;
      return success(status.isGranted);
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ContactSyncResult>> syncContacts() async {
    try {
      // Check permission
      final permissionResult = await checkPermission();
      if (permissionResult.isFailure || !permissionResult.valueOrNull!) {
        return failure(const PermissionDeniedFailure(
          message: 'Contacts permission not granted',
        ));
      }

      // Get native contacts
      final nativeContacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      // Convert to contact models
      final contacts = <ContactModel>[];
      final allPhoneNumbers = <String>[];

      for (final nativeContact in nativeContacts) {
        if (nativeContact.phones.isEmpty) continue;

        final phoneNumbers = nativeContact.phones
            .map((p) => _normalizePhoneNumber(p.number))
            .where((p) => p.isNotEmpty)
            .toList();

        if (phoneNumbers.isEmpty) continue;

        allPhoneNumbers.addAll(phoneNumbers);

        contacts.add(ContactModel(
          id: nativeContact.id,
          displayName: nativeContact.displayName,
          phoneNumbers: phoneNumbers,
          photoUri: nativeContact.photo?.toString(),
        ));
      }

      // Get registered users from Firestore
      final usersResult = await _userRepository.searchUsersByPhoneNumbers(
        allPhoneNumbers.toSet().toList(),
      );

      if (usersResult.isFailure) {
        return failure(usersResult.failureOrNull!);
      }

      final registeredUsers = usersResult.valueOrNull ?? [];
      final registeredPhoneNumbers = registeredUsers
          .map((u) => _normalizePhoneNumber(u.phoneNumber))
          .toSet();

      // Separate registered and unregistered contacts
      final registeredContacts = <ContactModel>[];
      final unregisteredContacts = <ContactModel>[];

      for (final contact in contacts) {
        final isRegistered = contact.phoneNumbers.any(
          (phone) => registeredPhoneNumbers.contains(phone),
        );

        if (isRegistered) {
          // Find matching user
          final matchingUser = registeredUsers.firstWhere(
            (u) => contact.phoneNumbers.contains(
              _normalizePhoneNumber(u.phoneNumber),
            ),
            orElse: () => throw Exception('User not found'),
          );

          registeredContacts.add(contact.copyWith(
            isRegistered: true,
            registeredUserId: matchingUser.uid,
          ));
        } else {
          unregisteredContacts.add(contact);
        }
      }

      final result = ContactSyncResult(
        registeredContacts: registeredContacts,
        unregisteredContacts: unregisteredContacts,
        totalContacts: contacts.length,
        syncTime: DateTime.now(),
      );

      // Cache results
      await _cacheContacts(result);

      return success(result);
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ContactSyncResult>> getCachedContacts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(PrefKeys.cachedContacts);

      if (cachedData == null) {
        return failure(const CacheFailure(message: 'No cached contacts'));
      }

      // Parse cached data (simplified - in production use proper serialization)
      // For now, return empty result to trigger fresh sync
      return failure(const CacheFailure(message: 'Cache parsing not implemented'));
    } catch (e) {
      return failure(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<ContactModel>>> getRegisteredContacts() async {
    final result = await syncContacts();
    if (result.isFailure) {
      return failure(result.failureOrNull!);
    }
    return success(result.valueOrNull!.registeredContacts);
  }

  @override
  Future<Result<ContactModel?>> findContactByPhoneNumber(
    String phoneNumber,
  ) async {
    try {
      final normalizedPhone = _normalizePhoneNumber(phoneNumber);

      // Check permission
      final hasPermission = await checkPermission();
      if (hasPermission.isFailure || !hasPermission.valueOrNull!) {
        return failure(const PermissionDeniedFailure());
      }

      // Search in native contacts
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
      );

      for (final contact in contacts) {
        for (final phone in contact.phones) {
          if (_normalizePhoneNumber(phone.number) == normalizedPhone) {
            return success(ContactModel(
              id: contact.id,
              displayName: contact.displayName,
              phoneNumbers: [normalizedPhone],
              photoUri: contact.photo?.toString(),
            ));
          }
        }
      }

      return success(null);
    } catch (e) {
      return failure(UnknownFailure(message: e.toString()));
    }
  }

  /// Normalize phone number for comparison
  String _normalizePhoneNumber(String phoneNumber) {
    // Remove all non-digit characters except +
    var normalized = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Remove leading 0 and add country code if needed (customize for your region)
    if (normalized.startsWith('0') && !normalized.startsWith('00')) {
      // Assuming India (+91) - modify for your target region
      normalized = '+91${normalized.substring(1)}';
    }

    return normalized;
  }

  /// Cache contacts to local storage
  Future<void> _cacheContacts(ContactSyncResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Simplified caching - in production, use proper JSON serialization
      await prefs.setString(
        PrefKeys.cachedContacts,
        result.syncTime.toIso8601String(),
      );
      await prefs.setString(
        PrefKeys.lastSyncTime,
        result.syncTime.toIso8601String(),
      );
    } catch (e) {
      // Ignore caching errors
    }
  }
}

import 'package:equatable/equatable.dart';

/// Contact model representing a phone contact
class ContactModel extends Equatable {
  final String id;
  final String displayName;
  final List<String> phoneNumbers;
  final String? photoUri;
  final bool isRegistered;
  final String? registeredUserId;

  const ContactModel({
    required this.id,
    required this.displayName,
    required this.phoneNumbers,
    this.photoUri,
    this.isRegistered = false,
    this.registeredUserId,
  });

  /// Create a copy with updated fields
  ContactModel copyWith({
    String? id,
    String? displayName,
    List<String>? phoneNumbers,
    String? photoUri,
    bool? isRegistered,
    String? registeredUserId,
  }) {
    return ContactModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      phoneNumbers: phoneNumbers ?? this.phoneNumbers,
      photoUri: photoUri ?? this.photoUri,
      isRegistered: isRegistered ?? this.isRegistered,
      registeredUserId: registeredUserId ?? this.registeredUserId,
    );
  }

  /// Convert to map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName': displayName,
      'phoneNumbers': phoneNumbers,
      'photoUri': photoUri,
      'isRegistered': isRegistered,
      'registeredUserId': registeredUserId,
    };
  }

  /// Create from map
  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map['id'] as String,
      displayName: map['displayName'] as String,
      phoneNumbers: List<String>.from(map['phoneNumbers'] ?? []),
      photoUri: map['photoUri'] as String?,
      isRegistered: map['isRegistered'] as bool? ?? false,
      registeredUserId: map['registeredUserId'] as String?,
    );
  }

  /// Get primary phone number (first one)
  String get primaryPhoneNumber =>
      phoneNumbers.isNotEmpty ? phoneNumbers.first : '';

  /// Get normalized phone number for matching
  String get normalizedPhoneNumber {
    final phone = primaryPhoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    return phone;
  }

  /// Get initials for avatar placeholder
  String get initials {
    final parts = displayName.trim().split(' ');
    if (parts.length > 1) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  @override
  List<Object?> get props => [
        id,
        displayName,
        phoneNumbers,
        photoUri,
        isRegistered,
        registeredUserId,
      ];

  @override
  String toString() =>
      'ContactModel(id: $id, name: $displayName, isRegistered: $isRegistered)';
}

/// Model for contact sync result
class ContactSyncResult extends Equatable {
  final List<ContactModel> registeredContacts;
  final List<ContactModel> unregisteredContacts;
  final int totalContacts;
  final DateTime syncTime;

  const ContactSyncResult({
    required this.registeredContacts,
    required this.unregisteredContacts,
    required this.totalContacts,
    required this.syncTime,
  });

  @override
  List<Object?> get props => [
        registeredContacts,
        unregisteredContacts,
        totalContacts,
        syncTime,
      ];
}

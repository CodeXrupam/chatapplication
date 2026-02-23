import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// User model representing a chat user
class UserModel extends Equatable {
  final String uid;
  final String phoneNumber;
  final String? name;
  final String? profilePhoto;
  final String? about;
  final DateTime? lastSeen;
  final bool isOnline;
  final String? fcmToken;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.uid,
    required this.phoneNumber,
    this.name,
    this.profilePhoto,
    this.about,
    this.lastSeen,
    this.isOnline = false,
    this.fcmToken,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create a copy with updated fields
  UserModel copyWith({
    String? uid,
    String? phoneNumber,
    String? name,
    String? profilePhoto,
    String? about,
    DateTime? lastSeen,
    bool? isOnline,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      about: about ?? this.about,
      lastSeen: lastSeen ?? this.lastSeen,
      isOnline: isOnline ?? this.isOnline,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'name': name,
      'profilePhoto': profilePhoto,
      'about': about,
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      'isOnline': isOnline,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Create from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      phoneNumber: map['phoneNumber'] as String,
      name: map['name'] as String?,
      profilePhoto: map['profilePhoto'] as String?,
      about: map['about'] as String?,
      lastSeen: map['lastSeen'] != null
          ? (map['lastSeen'] as Timestamp).toDate()
          : null,
      isOnline: map['isOnline'] as bool? ?? false,
      fcmToken: map['fcmToken'] as String?,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Create from Firestore document snapshot
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromMap({...data, 'uid': doc.id});
  }

  /// Get display name (name or phone number)
  String get displayName => name ?? phoneNumber;

  /// Get initials for avatar placeholder
  String get initials {
    if (name != null && name!.isNotEmpty) {
      final parts = name!.trim().split(' ');
      if (parts.length > 1) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return name![0].toUpperCase();
    }
    return phoneNumber.isNotEmpty ? phoneNumber[0].toUpperCase() : '?';
  }

  @override
  List<Object?> get props => [
        uid,
        phoneNumber,
        name,
        profilePhoto,
        about,
        lastSeen,
        isOnline,
        fcmToken,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() => 'UserModel(uid: $uid, name: $name, phone: $phoneNumber)';
}

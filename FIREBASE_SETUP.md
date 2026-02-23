# Firebase Setup Guide

## 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: `univers-chat`
4. Disable Google Analytics (optional)
5. Click "Create Project"

## 2. Register Android App

1. In Firebase Console, click the Android icon to add an app
2. Enter package name: `com.example.univers_chat`
3. Enter app nickname: `Univers Chat`
4. Click "Register App"
5. Download `google-services.json`
6. Place it in: `android/app/google-services.json`

## 3. Enable Firebase Services

### Firestore Database
1. Go to "Firestore Database" in Firebase Console
2. Click "Create Database"
3. Choose "Start in production mode"
4. Select a location closest to your users
5. Click "Enable"

### Realtime Database
1. Go to "Realtime Database" in Firebase Console
2. Click "Create Database"
3. Choose "Start in locked mode"
4. Select a location
5. Click "Enable"

### Firebase Storage
1. Go to "Storage" in Firebase Console
2. Click "Get Started"
3. Choose "Start in production mode"
4. Select a location
5. Click "Done"

### Firebase Cloud Messaging
1. Go to "Cloud Messaging" in Firebase Console
2. Click "Enable"
3. Note the Server Key for backend integration

## 4. Deploy Security Rules

### Firestore Rules
1. Go to Firestore Database > Rules
2. Copy contents from `firestore.rules` file
3. Click "Publish"

### Storage Rules
1. Go to Storage > Rules
2. Copy contents from `storage.rules` file
3. Click "Publish"

### Firestore Indexes
1. Go to Firestore Database > Indexes
2. Click "Add Index" for each index in `firestore.indexes.json`
3. Or use Firebase CLI to deploy indexes

## 5. Firebase CLI Setup (Optional)

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize project
firebase init

# Deploy rules and indexes
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only storage:rules
```

## 6. Flutter Configuration

Add to `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^3.8.0
  cloud_firestore: ^5.5.0
  firebase_database: ^11.1.6
  firebase_storage: ^12.3.6
  firebase_messaging: ^15.1.5
```

## 7. Android Configuration

### google-services.json
Place the downloaded file at:
```
android/app/google-services.json
```

### build.gradle (Project level)
Already configured in `android/build.gradle.kts`

### build.gradle (App level)
Already configured in `android/app/build.gradle.kts`

## 8. Test Firebase Connection

Run the app and check if Firebase initializes correctly:
```bash
flutter run
```

Check console for:
- "Firebase Service initialized" message
- No Firebase connection errors

## 9. Create Test Users

Use Firebase Console or run the app to create users:

```dart
// Example: Create a test user
final userRepo = UserRepositoryImpl();
await userRepo.createUser(
  userId: 'test_user_1',
  phoneNumber: '+911234567890',
  name: 'Test User',
  about: 'Hello! I am using Univers Chat',
);
```

## 10. Firestore Data Structure

### Users Collection
```
/users/{userId}
  - uid: string
  - phoneNumber: string
  - name: string
  - profilePhoto: string (URL)
  - about: string
  - lastSeen: timestamp
  - isOnline: boolean
  - fcmToken: string
  - createdAt: timestamp
  - updatedAt: timestamp
```

### Chats Collection
```
/chats/{chatId}
  - chatId: string
  - participants: array<string>
  - lastMessage: string
  - lastMessageSenderId: string
  - lastTimestamp: timestamp
  - lastMessageType: string
  - isGroup: boolean
  - groupName: string (optional)
  - groupPhoto: string (optional)
  - adminId: string (optional)
  - unreadCount: map<string, int>
  - readReceipts: map<string, timestamp>
  - createdAt: timestamp
  - updatedAt: timestamp
```

### Messages Subcollection
```
/chats/{chatId}/messages/{messageId}
  - messageId: string
  - chatId: string
  - senderId: string
  - text: string
  - type: string (text, image, video, voice, file)
  - mediaUrl: string (optional)
  - mediaName: string (optional)
  - mediaSize: int (optional)
  - timestamp: timestamp
  - isRead: boolean
  - isDelivered: boolean
  - readBy: map<string, timestamp>
  - deliveredTo: map<string, timestamp>
  - replyToMessageId: string (optional)
  - replyToText: string (optional)
  - replyToSenderId: string (optional)
  - editedAt: timestamp (optional)
  - isDeleted: boolean
```

### Realtime Database Structure
```
/presence/{userId}
  - isOnline: boolean
  - lastSeen: timestamp

/typing/{chatId}/{userId}
  - isTyping: boolean
  - timestamp: timestamp
```

## Troubleshooting

### Firebase Not Initializing
- Check `google-services.json` is in correct location
- Verify package name matches Firebase project
- Clean and rebuild: `flutter clean && flutter pub get`

### Permission Denied Errors
- Check security rules are deployed
- Verify user is authenticated
- Check Firestore indexes are created

### Push Notifications Not Working
- Verify FCM token is being saved
- Check notification permissions are granted
- Test with Firebase Console > Cloud Messaging

## Next Steps

1. Set up Firebase Authentication (if needed)
2. Configure Cloud Functions for server-side logic
3. Set up Firebase Analytics for usage tracking
4. Configure Firebase Crashlytics for error reporting
5. Set up Firebase Performance Monitoring


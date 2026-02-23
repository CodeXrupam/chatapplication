import 'package:flutter/material.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/signup_screen.dart';
import '../features/chat/presentation/screens/chat_list_screen.dart';
import '../features/chat/presentation/screens/chat_detail_screen.dart';
import '../features/contacts/presentation/screens/contacts_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../shared/widgets/main_screen.dart';

/// App routes configuration
class AppRoutes {
  AppRoutes._();

  // Route names
  static const String welcome = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String chatList = '/chats';
  static const String chatDetail = '/chat';
  static const String contacts = '/contacts';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String groupCreate = '/group/create';

  /// Route generator
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case welcome:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );

      case signup:
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
        );

      case chatList:
        return MaterialPageRoute(
          builder: (_) => const ChatListScreen(),
        );

      case chatDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ChatDetailScreen(
            chatId: args?['chatId'] as String?,
            otherUserId: args?['otherUserId'] as String?,
            otherUserName: args?['otherUserName'] as String?,
          ),
        );

      case contacts:
        return MaterialPageRoute(
          builder: (_) => const ContactsScreen(),
        );

      case profile:
        final userId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => ProfileScreen(userId: userId),
        );

      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
        );
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/routes.dart';
import 'config/theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

/// Main application widget
class UniversChatApp extends ConsumerWidget {
  const UniversChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // Determine initial route based on auth state
    final initialRoute = authState.isAuthenticated ? AppRoutes.home : AppRoutes.welcome;

    return MaterialApp(
      title: 'Manychat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: initialRoute,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/routes.dart';
import '../../../../config/theme.dart';
import '../providers/auth_provider.dart';

/// Welcome/Onboarding screen with purple gradient
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to auth state
    ref.listen(authProvider, (previous, next) {
      if (next.isAuthenticated) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF8B5CF6), // Purple 500
              Color(0xFF7C3AED), // Purple 600
              Color(0xFF6D28D9), // Purple 700
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const Spacer(flex: 2),
                // Logo and decorative elements
                _buildLogoSection(),
                const Spacer(flex: 1),
                // App name
                const Text(
                  'Manychat',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Stay Connected, Your Way',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const Spacer(flex: 2),
                // Google Sign In
                _buildSocialLoginButton(
                  context,
                  icon: Icons.g_mobiledata,
                  label: 'Continue with Google',
                  backgroundColor: Colors.white,
                  textColor: Colors.black,
                  onTap: () => _handleGoogleLogin(ref),
                ),
                const SizedBox(height: 12),
                // Email Sign In
                _buildSocialLoginButton(
                  context,
                  icon: Icons.email_outlined,
                  label: 'Continue with Email',
                  backgroundColor: Colors.transparent,
                  textColor: Colors.white,
                  borderColor: Colors.white30,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                ),
                const SizedBox(height: 12),
                // Phone Sign In
                _buildSocialLoginButton(
                  context,
                  icon: Icons.phone_outlined,
                  label: 'Continue with Phone',
                  backgroundColor: Colors.transparent,
                  textColor: Colors.white,
                  borderColor: Colors.white30,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                ),
                const SizedBox(height: 24),
                // Already a member text
                const Text(
                  'Already a Member?',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                // Log In button
                _buildLoginButton(context),
                const SizedBox(height: 24),
                // Terms and privacy
                _buildTermsText(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Decorative circles
        Positioned(
          left: -20,
          top: 20,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.yellow.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          right: -10,
          top: 0,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.pink.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          left: 40,
          bottom: 0,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Chat bubbles decoration
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildChatBubble(
              color: Colors.yellow,
              icon: Icons.chat_bubble,
              size: 40,
            ),
            const SizedBox(width: 8),
            _buildChatBubble(
              color: Colors.pink,
              icon: Icons.favorite,
              size: 50,
            ),
            const SizedBox(width: 8),
            _buildChatBubble(
              color: Colors.green,
              icon: Icons.chat_bubble_outline,
              size: 35,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChatBubble({
    required Color color,
    required IconData icon,
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: size * 0.5,
      ),
    );
  }

  Widget _buildSocialLoginButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color backgroundColor = Colors.black,
    Color textColor = Colors.white,
    Color? borderColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(30),
          border: borderColor != null ? Border.all(color: borderColor) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.login),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: const Center(
          child: Text(
            'Log In',
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTermsText() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          color: Colors.white60,
          fontSize: 12,
        ),
        children: [
          TextSpan(text: 'By signing up, you accept our '),
          TextSpan(
            text: 'Terms of Service',
            style: TextStyle(
              decoration: TextDecoration.underline,
              color: Colors.white70,
            ),
          ),
          TextSpan(text: ' and acknowledge that you have read our '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(
              decoration: TextDecoration.underline,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  void _handleGoogleLogin(WidgetRef ref) {
    ref.read(authProvider.notifier).signInWithGoogle();
  }
}

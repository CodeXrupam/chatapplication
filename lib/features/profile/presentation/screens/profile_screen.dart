import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/theme.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../chat/presentation/providers/chat_providers.dart';

/// Profile screen
class ProfileScreen extends ConsumerWidget {
  final String? userId;

  const ProfileScreen({super.key, this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserIdProvider) ?? '';
    final targetUserId = userId ?? currentUserId;
    final isCurrentUser = targetUserId == currentUserId;

    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isCurrentUser ? 'My Profile' : 'Profile'),
        actions: isCurrentUser
            ? [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    // TODO: Edit profile
                  },
                ),
              ]
            : null,
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('User not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Avatar
                UserAvatar(
                  imageUrl: user.profilePhoto,
                  name: user.displayName,
                  size: 120,
                  onTap: isCurrentUser
                      ? () {
                          // TODO: Change profile photo
                        }
                      : null,
                ),
                const SizedBox(height: 16),

                // Name
                Text(
                  user.displayName,
                  style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),

                // Phone
                Text(
                  user.phoneNumber,
                  style: context.textTheme.bodyLarge?.copyWith(
                        color: context.isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondary,
                      ),
                ),

                const SizedBox(height: 32),

                // About
                if (user.about != null && user.about!.isNotEmpty)
                  _buildInfoCard(
                    context,
                    icon: Icons.info_outline,
                    title: 'About',
                    value: user.about!,
                  ),

                // Status
                _buildInfoCard(
                  context,
                  icon: Icons.circle,
                  title: 'Status',
                  value: user.isOnline ? 'Online' : 'Offline',
                  valueColor: user.isOnline ? AppColors.online : AppColors.offline,
                ),

                // Joined date
                _buildInfoCard(
                  context,
                  icon: Icons.calendar_today,
                  title: 'Joined',
                  value: _formatDate(user.createdAt),
                ),

                if (isCurrentUser) ...[
                  const SizedBox(height: 32),

                  // Settings button
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Settings'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(context, '/settings');
                    },
                  ),

                  // Logout button
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Logout', style: TextStyle(color: Colors.red)),
                    onTap: () {
                      // TODO: Logout
                    },
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: context.textTheme.bodySmall),
        subtitle: Text(
          value,
          style: context.textTheme.bodyLarge?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

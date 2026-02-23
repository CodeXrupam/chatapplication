import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/routes.dart';
import '../../../../config/theme.dart';
import '../../../../shared/models/contact_model.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../providers/contact_providers.dart';

/// Contacts screen
class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(filteredRegisteredContactsProvider);
    final permissionAsync = ref.watch(contactsPermissionProvider);
    final searchQuery = ref.watch(contactSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Show search
              showSearch(
                context: context,
                delegate: ContactSearchDelegate(ref),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Show menu
            },
          ),
        ],
      ),
      body: permissionAsync.when(
        data: (hasPermission) {
          if (!hasPermission) {
            return _PermissionDeniedView(
              onRequestPermission: () {
                ref.read(contactActionsProvider).requestPermission();
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await ref.read(contactActionsProvider).refreshContacts();
            },
            child: contactsAsync.when(
              data: (contacts) {
                if (contacts.isEmpty) {
                  return const _EmptyContactsView();
                }

                return ListView.builder(
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return _ContactListTile(
                      contact: contact,
                      onTap: () => _onContactTap(context, ref, contact),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(contactActionsProvider).refreshContacts();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error checking permission')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Create new group
        },
        child: const Icon(Icons.group_add),
      ),
    );
  }

  void _onContactTap(BuildContext context, WidgetRef ref, ContactModel contact) {
    if (contact.registeredUserId != null) {
      // Create or open chat
      Navigator.pushNamed(
        context,
        AppRoutes.chatDetail,
        arguments: {
          'otherUserId': contact.registeredUserId,
          'otherUserName': contact.displayName,
        },
      );
    }
  }
}

/// Permission denied view
class _PermissionDeniedView extends StatelessWidget {
  final VoidCallback onRequestPermission;

  const _PermissionDeniedView({required this.onRequestPermission});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.contacts_outlined,
            size: 80,
            color: context.isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'Contacts Permission Required',
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Please grant permission to access your contacts to find friends using the app.',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                    color: context.isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary,
                  ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onRequestPermission,
            child: const Text('Grant Permission'),
          ),
        ],
      ),
    );
  }
}

/// Empty contacts view
class _EmptyContactsView extends StatelessWidget {
  const _EmptyContactsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: context.isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'No contacts found',
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Your contacts who use this app will appear here',
            style: context.textTheme.bodyMedium?.copyWith(
                  color: context.isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

/// Contact list tile
class _ContactListTile extends StatelessWidget {
  final ContactModel contact;
  final VoidCallback onTap;

  const _ContactListTile({
    required this.contact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: UserAvatar(
        name: contact.displayName,
        size: 48,
      ),
      title: Text(
        contact.displayName,
        style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      subtitle: Text(
        contact.primaryPhoneNumber,
        style: context.textTheme.bodyMedium?.copyWith(
              color: context.isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondary,
            ),
      ),
      trailing: contact.isRegistered
          ? const Icon(Icons.chat_bubble_outline, color: AppColors.primary)
          : const Icon(Icons.person_add_outlined, color: Colors.grey),
    );
  }
}

/// Contact search delegate
class ContactSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;

  ContactSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    // Update search query in provider
    ref.read(contactSearchQueryProvider.notifier).state = query;

    final contactsAsync = ref.watch(filteredRegisteredContactsProvider);

    return contactsAsync.when(
      data: (contacts) {
        if (contacts.isEmpty) {
          return const Center(child: Text('No contacts found'));
        }

        return ListView.builder(
          itemCount: contacts.length,
          itemBuilder: (context, index) {
            final contact = contacts[index];
            return _ContactListTile(
              contact: contact,
              onTap: () {
                close(context, contact.registeredUserId ?? '');
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
    );
  }
}

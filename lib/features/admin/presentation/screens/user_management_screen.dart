import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/user_management_providers.dart';

class UserManagementScreen extends ConsumerWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<UserProfile>> usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de usuarios')),
      body: usersAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudieron cargar los usuarios.',
          onRetry: () => ref.invalidate(allUsersProvider),
        ),
        data: (List<UserProfile> users) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: users.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (BuildContext context, int index) {
            final UserProfile user = users[index];
            return _UserTile(user: user);
          },
        ),
      ),
    );
  }
}

class _UserTile extends ConsumerWidget {
  const _UserTile({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? currentUserId =
        ref.read(supabaseClientProvider).auth.currentUser?.id;
    final bool isCurrentUser = user.id == currentUserId;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: user.isActive
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
            : Colors.grey.withValues(alpha: 0.2),
        child: Text(
          user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
          style: TextStyle(
            color: user.isActive
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
          ),
        ),
      ),
      title: Text(
        '${user.fullName}${isCurrentUser ? ' (tú)' : ''}',
      ),
      subtitle: Text(user.email),
      trailing: isCurrentUser
          ? Chip(
        label: const Text('Tu cuenta'),
        visualDensity: VisualDensity.compact,
      )
          : Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Selector de rol
          DropdownButton<UserRole>(
            value: user.role,
            underline: const SizedBox.shrink(),
            items: UserRole.values
                .map(
                  (UserRole r) => DropdownMenuItem<UserRole>(
                value: r,
                child: Text(r.displayName),
              ),
            )
                .toList(),
            onChanged: (UserRole? newRole) async {
              if (newRole == null || newRole == user.role) return;
              final bool? confirmed = await showDialog<bool>(
                context: context,
                builder: (BuildContext dialogContext) => AlertDialog(
                  title: const Text('Cambiar rol'),
                  content: Text(
                    '¿Cambiar el rol de ${user.fullName} '
                        'a ${newRole.displayName}?',
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () =>
                          Navigator.of(dialogContext).pop(false),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(dialogContext).pop(true),
                      child: const Text('Confirmar'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref
                    .read(userManagementControllerProvider.notifier)
                    .updateRole(user.id, newRole);
              }
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          // Toggle activo/inactivo
          Switch(
            value: user.isActive,
            onChanged: (bool value) async {
              await ref
                  .read(userManagementControllerProvider.notifier)
                  .setActive(user.id, value);
            },
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../constants/role_permissions.dart';

/// Oculta/muestra contenido según el permiso del usuario actual.
///
/// Uso:
/// ```dart
/// RoleGate(
///   permission: Permission.manageInventory,
///   child: AppButton(label: 'Nuevo producto', onPressed: ...),
/// )
/// ```
class RoleGate extends ConsumerWidget {
  const RoleGate({
    required this.permission,
    required this.child,
    super.key,
    this.fallback,
  });

  final Permission permission;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserRole? role = ref.watch(currentUserRoleProvider);
    final bool allowed = role != null && RolePermissions.has(role, permission);

    if (allowed) return child;
    return fallback ?? const SizedBox.shrink();
  }
}

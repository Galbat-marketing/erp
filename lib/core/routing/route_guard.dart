import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../constants/role_permissions.dart';

/// Reglas de acceso a rutas, separadas del widget tree para poder
/// testearlas de forma aislada.
abstract class RouteGuard {
  /// Devuelve `true` si el usuario actual (según [ref]) puede ver la ruta
  /// asociada al [permission] dado. Si no hay sesión, siempre es `false`.
  static bool canAccess(Ref ref, Permission permission) {
    final UserRole? role = ref.read(currentUserRoleProvider);
    if (role == null) return false;
    return RolePermissions.has(role, permission);
  }

  /// Igual que [canAccess] pero acepta una lista; basta con que el rol
  /// tenga AL MENOS uno de los permisos.
  static bool canAccessAny(Ref ref, List<Permission> permissions) {
    final UserRole? role = ref.read(currentUserRoleProvider);
    if (role == null) return false;
    return permissions.any((Permission p) => RolePermissions.has(role, p));
  }
}
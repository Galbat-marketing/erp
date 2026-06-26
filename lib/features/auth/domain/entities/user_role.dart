/// Roles del sistema. El valor `value` debe coincidir EXACTAMENTE con el
/// enum `user_role` definido en Postgres (ver supabase/migrations).
enum UserRole {
  admin('admin'),
  contador('contador'),
  vendedor('vendedor'),
  usuario('usuario');

  const UserRole(this.value);

  final String value;

  static UserRole fromString(String raw) {
    return UserRole.values.firstWhere(
      (UserRole r) => r.value == raw,
      orElse: () => UserRole.usuario,
    );
  }

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.contador:
        return 'Contador';
      case UserRole.vendedor:
        return 'Vendedor';
      case UserRole.usuario:
        return 'Usuario';
    }
  }
}

import '../../features/auth/domain/entities/user_role.dart';

/// Definición granular de permisos por módulo y acción.
///
/// Cada feature consulta este mapa en lugar de hardcodear condicionales
/// de rol disperso por la UI. Si un permiso no aparece, se asume `false`.
enum Permission {
  // Contabilidad
  viewAccounting,
  manageAccountingEntries,
  viewFinancialReports,
  exportFinancialReports,

  // Ventas
  viewSales,
  createSale,
  manageCustomers,
  viewSalesReports,

  // Inventario
  viewInventory,
  manageInventory,
  manageSuppliers,
  viewInventoryAudit,

  // Citas
  viewAppointments,
  manageOwnAppointments,
  manageAllAppointments,

  // Administración
  manageUsers,
  manageRoles,
  viewAuditLog,
}

abstract class RolePermissions {
  static const Map<UserRole, Set<Permission>> _matrix =
  <UserRole, Set<Permission>>{
    UserRole.admin: <Permission>{
      Permission.viewAccounting,
      Permission.manageAccountingEntries,
      Permission.viewFinancialReports,
      Permission.exportFinancialReports,
      Permission.viewSales,
      Permission.createSale,
      Permission.manageCustomers,
      Permission.viewSalesReports,
      Permission.viewInventory,
      Permission.manageInventory,
      Permission.manageSuppliers,
      Permission.viewInventoryAudit,
      Permission.viewAppointments,
      Permission.manageOwnAppointments,
      Permission.manageAllAppointments,
      Permission.manageUsers,
      Permission.manageRoles,
      Permission.viewAuditLog,
    },
    UserRole.contador: <Permission>{
      Permission.viewAccounting,
      Permission.manageAccountingEntries,
      Permission.viewFinancialReports,
      Permission.exportFinancialReports,
      Permission.viewSalesReports,
      Permission.viewInventory,
      Permission.viewAppointments,
      Permission.manageOwnAppointments,
    },
    UserRole.vendedor: <Permission>{
      Permission.viewSales,
      Permission.createSale,
      Permission.manageCustomers,
      Permission.viewSalesReports,
      Permission.viewInventory,
      Permission.viewAppointments,
      Permission.manageOwnAppointments,
    },
    UserRole.usuario: <Permission>{
      Permission.viewAppointments,
      Permission.manageOwnAppointments,
    },
  };

  static bool has(UserRole role, Permission permission) {
    return _matrix[role]?.contains(permission) ?? false;
  }

  static Set<Permission> permissionsFor(UserRole role) {
    return _matrix[role] ?? <Permission>{};
  }
}
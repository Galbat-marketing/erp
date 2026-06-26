import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../constants/app_spacing.dart';
import '../constants/role_permissions.dart';
import '../routing/app_router.dart';

class SidebarItem {
  const SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
    this.requiredPermission,
  });

  final IconData icon;
  final String label;
  final String route;
  final Permission? requiredPermission;
}

const List<SidebarItem> kSidebarItems = <SidebarItem>[
  SidebarItem(
    icon: Icons.dashboard_outlined,
    label: 'Panel',
    route: AppRoutes.dashboard,
  ),
  SidebarItem(
    icon: Icons.account_balance_outlined,
    label: 'Contabilidad',
    route: AppRoutes.accounting,
    requiredPermission: Permission.viewAccounting,
  ),
  SidebarItem(
    icon: Icons.point_of_sale_outlined,
    label: 'Ventas',
    route: AppRoutes.sales,
    requiredPermission: Permission.viewSales,
  ),
  SidebarItem(
    icon: Icons.inventory_2_outlined,
    label: 'Inventario',
    route: AppRoutes.inventory,
    requiredPermission: Permission.viewInventory,
  ),
  // SidebarItem(
  //   icon: Icons.calendar_month_outlined,
  //   label: 'Citas',
  //   route: AppRoutes.appointments,
  //   requiredPermission: Permission.viewAppointments,
  // ),
  SidebarItem(
    icon: Icons.manage_accounts_outlined,
    label: 'Usuarios',
    route: AppRoutes.userManagement,
    requiredPermission: Permission.manageUsers,
  ),

];

class AppSidebar extends ConsumerWidget {
  const AppSidebar({super.key, this.extended = true});

  final bool extended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserRole? role = ref.watch(currentUserRoleProvider);
    final String currentLocation = GoRouterState.of(context).matchedLocation;
    final ThemeData theme = Theme.of(context);
    final Color sidebarColor = theme.cardTheme.color ?? theme.colorScheme.surface;

    final List<SidebarItem> visibleItems = kSidebarItems.where((SidebarItem item) {
      if (item.requiredPermission == null) return true;
      if (role == null) return false;
      return RolePermissions.has(role, item.requiredPermission!);
    }).toList();

    return Material(
      color: sidebarColor,
      child:  Container(
        width: extended ? 240 : 72,
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          border: Border(right: BorderSide(color: theme.dividerColor)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: <Widget>[
                  Icon(Icons.apartment_rounded, color: theme.colorScheme.primary),
                  if (extended) ...<Widget>[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'ERP Suite',
                        style: theme.textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                children: visibleItems.map((SidebarItem item) {
                  final bool selected = currentLocation.startsWith(item.route) &&
                      (item.route != AppRoutes.dashboard || currentLocation == AppRoutes.dashboard);
                  return ListTile(
                    leading: Icon(
                      item.icon,
                      color: selected ? theme.colorScheme.primary : null,
                    ),
                    title: extended
                        ? Text(
                      item.label,
                      style: TextStyle(
                        color: selected ? theme.colorScheme.primary : null,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    )
                        : null,
                    selected: selected,
                    selectedTileColor:
                    theme.colorScheme.primary.withValues(alpha: 0.08),
                    onTap: () => context.go(item.route),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    )
     ;
  }
}
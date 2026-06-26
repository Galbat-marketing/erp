import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/role_permissions.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../features/accounting/presentation/providers/accounting_providers.dart';
import '../../../../features/appointments/presentation/providers/appointments_providers.dart';
import '../../../../features/auth/domain/entities/user_role.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../../features/inventory/presentation/providers/inventory_providers.dart';
import '../../../../features/sales/presentation/providers/sales_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProvider);
    final UserRole? role = ref.watch(currentUserRoleProvider);

    ref.watch(registerFcmTokenOnStartupProvider);

    // Carga condicional según permisos del rol
    final canViewAccounting =
        role != null && RolePermissions.has(role, Permission.viewAccounting);
    final canViewSales =
        role != null && RolePermissions.has(role, Permission.viewSales);
    final canViewInventory =
        role != null && RolePermissions.has(role, Permission.viewInventory);
    final canViewAppointments =
        role != null && RolePermissions.has(role, Permission.viewAppointments);

    final financialSummaryAsync =
    canViewAccounting ? ref.watch(financialSummaryProvider) : null;
    final salesAsync =
    canViewSales ? ref.watch(salesProvider) : null;
    final lowStockAsync =
    canViewInventory ? ref.watch(lowStockProductsProvider) : null;
    final appointmentsAsync =
    canViewAppointments ? ref.watch(appointmentsInRangeProvider) : null;

    return AppScaffold(
      title: 'Panel principal',
      body: RefreshIndicator(
        onRefresh: () async {
          if (canViewAccounting) ref.invalidate(financialSummaryProvider);
          if (canViewSales) ref.invalidate(salesProvider);
          if (canViewInventory) ref.invalidate(lowStockProductsProvider);
          if (canViewAppointments) ref.invalidate(appointmentsInRangeProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg + 100, // 100 = altura del FAB + margen
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Saludo
              Text(
                'Hola, ${profile?.fullName.isNotEmpty == true ? profile!.fullName : profile?.email ?? ''}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Chip(
                label: Text(profile?.role.displayName ?? ''),
                avatar: const Icon(Icons.badge_outlined, size: 18),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Módulos visibles según rol
              if (canViewAccounting || canViewSales ||
                  canViewInventory || canViewAppointments) ...<Widget>[
                Text('Módulos', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool wide = constraints.maxWidth > 700;
                    final List<Widget> cards = <Widget>[
                      if (canViewAccounting)
                        _ModuleCard(
                          icon: Icons.account_balance_outlined,
                          label: 'Contabilidad',
                          color: const Color(0xFF1B2A4A),
                          description: financialSummaryAsync!.when(
                            data: (s) =>
                            'Resultado neto: \$${s.netResult.toStringAsFixed(2)}',
                            loading: () => 'Cargando...',
                            error: (_, __) => 'Ver ingresos y egresos',
                          ),
                          onTap: () => context.go(AppRoutes.accounting),
                        ),
                      if (canViewSales)
                        _ModuleCard(
                          icon: Icons.point_of_sale_outlined,
                          label: 'Ventas',
                          color: const Color(0xFF2E7D32),
                          description: salesAsync!.when(
                            data: (s) =>
                            '${s.length} ventas este periodo',
                            loading: () => 'Cargando...',
                            error: (_, __) => 'Gestionar ventas y clientes',
                          ),
                          onTap: () => context.go(AppRoutes.sales),
                        ),
                      if (canViewInventory)
                        _ModuleCard(
                          icon: Icons.inventory_2_outlined,
                          label: 'Inventario',
                          color: const Color(0xFFC9A24B),
                          description: lowStockAsync!.when(
                            data: (p) => p.isEmpty
                                ? 'Stock en niveles normales'
                                : '⚠ ${p.length} producto(s) con bajo stock',
                            loading: () => 'Cargando...',
                            error: (_, __) => 'Control de productos y stock',
                          ),
                          onTap: () => context.go(AppRoutes.inventory),
                        ),
                      if (canViewAppointments)
                        _ModuleCard(
                          icon: Icons.calendar_month_outlined,
                          label: 'Citas',
                          color: const Color(0xFF0288D1),
                          description: appointmentsAsync!.when(
                            data: (a) {
                              final int active = a
                                  .where((appt) => appt.status.isActive)
                                  .length;
                              return '$active cita(s) activa(s) este mes';
                            },
                            loading: () => 'Cargando...',
                            error: (_, __) => 'Agenda y recordatorios',
                          ),
                          onTap: () => context.go(AppRoutes.appointments),
                        ),
                    ];

                    if (cards.isEmpty) {
                      return const Center(
                        child: Text('No tienes módulos asignados a tu rol.'),
                      );
                    }

                    if (wide) {
                      return GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 2.5,
                        children: cards,
                      );
                    }
                    return Column(
                      children: cards
                          .map((w) => Padding(
                        padding: const EdgeInsets.only(
                            bottom: AppSpacing.md),
                        child: w,
                      ))
                          .toList(),
                    );
                  },
                ),
              ],

              const SizedBox(height: AppSpacing.xl),

              // Accesos rápidos filtrados por rol
              Text(
                'Accesos rápidos',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  if (canViewAccounting)
                    _QuickAction(
                      icon: Icons.receipt_long_outlined,
                      label: 'Nuevo asiento',
                      onTap: () => context.push(AppRoutes.journalEntryForm),
                    ),
                  if (canViewSales)
                    _QuickAction(
                      icon: Icons.add_shopping_cart_outlined,
                      label: 'Nueva venta',
                      onTap: () => context.push(AppRoutes.saleForm),
                    ),
                  if (canViewSales)
                    _QuickAction(
                      icon: Icons.person_add_outlined,
                      label: 'Nuevo cliente',
                      onTap: () => context.push(AppRoutes.customerForm),
                    ),
                  if (canViewInventory &&
                      RolePermissions.has(role!, Permission.manageInventory))
                    _QuickAction(
                      icon: Icons.swap_vert_rounded,
                      label: 'Movimiento stock',
                      onTap: () =>
                          context.push(AppRoutes.stockMovementForm),
                    ),
                  if (canViewAppointments)
                    _QuickAction(
                      icon: Icons.event_outlined,
                      label: 'Nueva cita',
                      onTap: () =>
                          context.push(AppRoutes.appointmentForm),
                    ),
                  if (canViewAccounting)
                    _QuickAction(
                      icon: Icons.summarize_outlined,
                      label: 'Reportes',
                      onTap: () =>
                          context.push(AppRoutes.financialReports),
                    ),
                  if (role == UserRole.admin)
                    _QuickAction(
                      icon: Icons.manage_accounts_outlined,
                      label: 'Gestión de usuarios',
                      onTap: () => context.push(AppRoutes.userManagement),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius:
                  BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(label,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
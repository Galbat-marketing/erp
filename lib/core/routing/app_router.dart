import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:newerp/core/widgets/module_shell.dart';
import 'package:newerp/features/admin/presentation/screens/user_management_screen.dart';
import 'package:newerp/features/inventory/domain/entities/inventory_product.dart';

import '../../features/accounting/presentation/screens/accounting_dashboard_screen.dart';
import '../../features/accounting/presentation/screens/accounts_payable_screen.dart';
import '../../features/accounting/presentation/screens/accounts_receivable_screen.dart';
import '../../features/accounting/presentation/screens/financial_reports_screen.dart';
import '../../features/accounting/presentation/screens/journal_entries_list_screen.dart';
import '../../features/accounting/presentation/screens/journal_entry_form_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../shared/home/presentation/screens/dashboard_screen.dart';
import '../../features/sales/presentation/screens/customer_form_screen.dart';
import '../../features/sales/presentation/screens/customers_screen.dart';
import '../../features/sales/presentation/screens/sale_detail_screen.dart';
import '../../features/sales/presentation/screens/sale_form_screen.dart';
import '../../features/sales/presentation/screens/sales_dashboard_screen.dart';
import '../../features/sales/presentation/screens/sales_list_screen.dart';
import '../../features/sales/presentation/screens/sales_reports_screen.dart';
import '../../features/inventory/presentation/screens/categories_suppliers_screen.dart';
import '../../features/inventory/presentation/screens/inventory_dashboard_screen.dart';
import '../../features/inventory/presentation/screens/movement_history_screen.dart';
import '../../features/inventory/presentation/screens/product_form_screen.dart';
import '../../features/inventory/presentation/screens/products_list_screen.dart';
import '../../features/inventory/presentation/screens/stock_movement_form_screen.dart';
import '../../features/appointments/presentation/screens/appointment_detail_screen.dart';
import '../../features/appointments/presentation/screens/appointment_form_screen.dart';
import '../../features/appointments/presentation/screens/appointments_calendar_screen.dart';



abstract class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';

  // Contabilidad
  static const String accounting = '/accounting';
  static const String journalEntryForm = '/accounting/journal-entries/new';
  static const String journalEntries = '/accounting/journal-entries';
  static const String accountsReceivable = '/accounting/receivable';
  static const String accountsPayable = '/accounting/payable';
  static const String financialReports = '/accounting/reports';


  // Ventas
  static const String sales = '/sales';
  static const String customers = '/sales/customers';
  static const String customerForm = '/sales/customers/new';
  static const String saleForm = '/sales/new';
  static const String salesList = '/sales/list';
  static const String saleDetail = '/sales/list/:id';
  static const String salesReports = '/sales/reports';

  // Inventario
  static const String inventory = '/inventory';
  static const String products = '/inventory/products';
  static const String productForm = '/inventory/products/new';
  static const String stockMovementForm = '/inventory/movements/new';
  static const String categoriesSuppliers = '/inventory/catalogs';
  static const String movementHistory = '/inventory/movements';
  static const String productEdit = '/inventory/products/edit';

  // Citas
  static const String appointments = '/appointments';
  static const String appointmentForm = '/appointments/new';
  static const String appointmentDetail = '/appointments/:id';


  static const String userManagement = '/admin/users';
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final AuthState authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      final bool isAuthenticated = authState is AuthAuthenticated;
      final bool isLoading = authState is AuthLoading || authState is AuthInitial;
      final String location = state.matchedLocation;

      final bool isOnAuthScreen =
          location == AppRoutes.login || location == AppRoutes.register;
      final bool isOnSplash = location == AppRoutes.splash;

      if (isLoading) {
        return isOnSplash ? null : AppRoutes.splash;
      }

      if (!isAuthenticated && !isOnAuthScreen) {
        return AppRoutes.login;
      }

      if (isAuthenticated && (isOnAuthScreen || isOnSplash)) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (BuildContext context, GoRouterState state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (BuildContext context, GoRouterState state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (BuildContext context, GoRouterState state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.accounting,
        builder: (BuildContext context, GoRouterState state) =>
  const ModuleShell(child:  AccountingDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.journalEntries,
        builder: (BuildContext context, GoRouterState state) =>
        const ModuleShell(child: JournalEntriesListScreen()),
      ),
      GoRoute(
        path: AppRoutes.journalEntryForm,
        builder: (BuildContext context, GoRouterState state) =>
        const ModuleShell(child: JournalEntryFormScreen()),
      ),
      GoRoute(
        path: AppRoutes.accountsReceivable,
        builder: (BuildContext context, GoRouterState state) =>
        const ModuleShell(child: AccountsReceivableScreen()),
      ),
      GoRoute(
        path: AppRoutes.accountsPayable,
        builder: (BuildContext context, GoRouterState state) =>
        const ModuleShell(child: AccountsPayableScreen()),
      ),
      GoRoute(
        path: AppRoutes.financialReports,
        builder: (BuildContext context, GoRouterState state) =>
        const ModuleShell(child: FinancialReportsScreen()),
      ),
      GoRoute(
        path: AppRoutes.sales,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: SalesDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.customers,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: CustomersScreen()),
      ),
      GoRoute(
        path: AppRoutes.customerForm,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: CustomerFormScreen()),
      ),
      GoRoute(
        path: AppRoutes.saleForm,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: SaleFormScreen()),
      ),
      GoRoute(
        path: AppRoutes.salesList,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: SalesListScreen()),
      ),
      GoRoute(
        path: AppRoutes.saleDetail,
        builder: (BuildContext context, GoRouterState state) =>
            SaleDetailScreen(saleId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.salesReports,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child:  SalesReportsScreen()),
      ),
      GoRoute(
        path: AppRoutes.inventory,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: InventoryDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.products,
        builder: (BuildContext context, GoRouterState state) {
          final bool onlyLowStock = (state.extra as bool?) ?? false;
          return ModuleShell(child: ProductsListScreen(onlyLowStock: onlyLowStock));
        },
      ),
      GoRoute(
        path: AppRoutes.productEdit,
        builder: (BuildContext context, GoRouterState state) {
          final InventoryProduct product = state.extra as InventoryProduct;
          return ProductFormScreen(product: product);
        },
      ),
      GoRoute(
        path: AppRoutes.productForm,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child:  ProductFormScreen()),
      ),
      GoRoute(
        path: AppRoutes.stockMovementForm,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: StockMovementFormScreen()),
      ),
      GoRoute(
        path: AppRoutes.categoriesSuppliers,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: CategoriesSuppliersScreen()),
      ),
      GoRoute(
        path: AppRoutes.movementHistory,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: MovementHistoryScreen()),
      ),
      GoRoute(
        path: AppRoutes.appointments,
        builder: (BuildContext context, GoRouterState state) => const ModuleShell(child: AppointmentsCalendarScreen()),
      ),
      GoRoute(
        path: AppRoutes.appointmentForm,
        builder: (BuildContext context, GoRouterState state) {
          final DateTime? initialDate = state.extra as DateTime?;
          return ModuleShell(child: AppointmentFormScreen(initialDate: initialDate));
        },

      ),
      GoRoute(
        path: AppRoutes.userManagement,
        builder: (BuildContext context, GoRouterState state) =>
  const ModuleShell(child:  UserManagementScreen()),
      ),
      GoRoute(
        path: AppRoutes.appointmentDetail,
        builder: (BuildContext context, GoRouterState state) =>
            AppointmentDetailScreen(appointmentId: state.pathParameters['id']!),
      ),
    ],
  );
});
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/role_permissions.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/role_gate.dart';
import '../../domain/entities/sales_report.dart';
import '../providers/sales_providers.dart';
import '../widgets/sales_chart.dart';

class SalesDashboardScreen extends ConsumerWidget {
  const SalesDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<SalesTimeseriesPoint>> timeseriesAsync =
    ref.watch(salesTimeseriesProvider);
    final SalesDateRange range = ref.watch(salesDateRangeProvider);
    final DateFormat monthFormat = DateFormat('MMMM yyyy', 'es');

    return AppScaffold(
      title: 'Ventas',
      actions: <Widget>[
        IconButton(
          tooltip: 'Cambiar periodo',
          icon: const Icon(Icons.calendar_month_outlined),
          onPressed: () async {
            final DateTimeRange? picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
              initialDateRange: DateTimeRange(start: range.start, end: range.end),
            );
            if (picked != null) {
              ref.read(salesDateRangeProvider.notifier).state =
                  SalesDateRange(start: picked.start, end: picked.end);
            }
          },
        ),
      ],
      floatingActionButton: RoleGate(
        permission: Permission.createSale,
        child: FloatingActionButton.extended(
          onPressed: () => context.push(AppRoutes.saleForm),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva venta'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(salesTimeseriesProvider),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(monthFormat.format(range.start), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              timeseriesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: LoadingIndicator(),
                ),
                error: (Object e, StackTrace s) => ErrorView(
                  message: 'No se pudo cargar la tendencia de ventas.',
                  onRetry: () => ref.invalidate(salesTimeseriesProvider),
                ),
                data: (List<SalesTimeseriesPoint> points) => SalesChart(points: points),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.salesList),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: const Text('Ver ventas'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.customers),
                      icon: const Icon(Icons.people_outline_rounded),
                      label: const Text('Clientes'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.salesReports),
                  icon: const Icon(Icons.bar_chart_rounded),
                  label: const Text('Reportes por vendedor y producto'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
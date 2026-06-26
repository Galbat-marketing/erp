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
import '../../domain/entities/financial_summary.dart';
import '../providers/accounting_providers.dart';
import '../widgets/balance_summary_card.dart';
import '../widgets/income_expense_chart.dart';

class AccountingDashboardScreen extends ConsumerWidget {
  const AccountingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<FinancialSummary> summaryAsync =
    ref.watch(financialSummaryProvider);
    final DateRange range = ref.watch(selectedDateRangeProvider);
    final DateFormat monthFormat = DateFormat('MMMM yyyy', 'es');

    return AppScaffold(
      title: 'Contabilidad',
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
              ref.read(selectedDateRangeProvider.notifier).state = DateRange(
                start: picked.start,
                end: picked.end,
              );
            }
          },
        ),
      ],
      floatingActionButton: RoleGate(
        permission: Permission.manageAccountingEntries,
        child: FloatingActionButton.extended(
          onPressed: () => context.push(AppRoutes.journalEntryForm),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nuevo asiento'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(financialSummaryProvider);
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
              Text(
                monthFormat.format(range.start),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              summaryAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: LoadingIndicator(),
                ),
                error: (Object error, StackTrace stackTrace) => ErrorView(
                  message: 'No se pudo cargar el resumen financiero.',
                  onRetry: () => ref.invalidate(financialSummaryProvider),
                ),
                data: (FinancialSummary summary) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        final bool wide = constraints.maxWidth > 700;
                        final List<Widget> cards = <Widget>[
                          BalanceSummaryCard(
                            label: 'Ingresos del periodo',
                            amount: summary.totalIncome,
                            icon: Icons.trending_up_rounded,
                            color: const Color(0xFF2E7D32),
                          ),
                          BalanceSummaryCard(
                            label: 'Egresos del periodo',
                            amount: summary.totalExpense,
                            icon: Icons.trending_down_rounded,
                            color: const Color(0xFFC62828),
                          ),
                          BalanceSummaryCard(
                            label: 'Resultado neto',
                            amount: summary.netResult,
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                          BalanceSummaryCard(
                            label: 'Por cobrar (total)',
                            amount: summary.totalReceivable,
                            icon: Icons.call_received_rounded,
                          ),
                          BalanceSummaryCard(
                            label: 'Por pagar (total)',
                            amount: summary.totalPayable,
                            icon: Icons.call_made_rounded,
                          ),
                        ];

                        return wide
                            ? GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: 2.2,
                          children: cards,
                        )
                            : Column(
                          children: cards
                              .map((Widget c) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: c,
                          ))
                              .toList(),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    IncomeExpenseChart(
                      totalIncome: summary.totalIncome,
                      totalExpense: summary.totalExpense,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.journalEntries),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: const Text('Ver asientos'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.financialReports),
                      icon: const Icon(Icons.summarize_outlined),
                      label: const Text('Reportes'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.accountsReceivable),
                      icon: const Icon(Icons.call_received_rounded),
                      label: const Text('Por cobrar'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.accountsPayable),
                      icon: const Icon(Icons.call_made_rounded),
                      label: const Text('Por pagar'),
                    ),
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
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/financial_summary.dart';
import '../providers/accounting_providers.dart';

class AccountsReceivableScreen extends ConsumerWidget {
  const AccountsReceivableScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'pagado':
        return AppColors.success;
      case 'parcial':
        return AppColors.warning;
      case 'vencido':
        return AppColors.error;
      default:
        return AppColors.info;
    }
  }

  Future<void> _showPaymentDialog(
      BuildContext context,
      WidgetRef ref,
      ReceivablePayable item,
      ) async {
    final TextEditingController controller = TextEditingController();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Registrar cobro'),
        content: AppTextField(
          label: 'Monto recibido',
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Registrar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final double? amount = double.tryParse(controller.text.replaceAll(',', '.'));
      if (amount == null || amount <= 0) return;

      final result = await ref.read(accountingRepositoryProvider).registerReceivablePayment(
        receivableId: item.id,
        amount: amount,
      );
      result.when(
        success: (_) => ref.invalidate(accountsReceivableProvider),
        failure: (failure) {
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(failure.message)));
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ReceivablePayable>> dataAsync =
    ref.watch(accountsReceivableProvider);
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Cuentas por cobrar')),
      body: dataAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudieron cargar las cuentas por cobrar.',
          onRetry: () => ref.invalidate(accountsReceivableProvider),
        ),
        data: (List<ReceivablePayable> items) {
          if (items.isEmpty) {
            return const Center(child: Text('No hay cuentas por cobrar registradas.'));
          }
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: DataTable2(
              columnSpacing: 16,
              minWidth: 700,
              columns: const <DataColumn2>[
                DataColumn2(label: Text('Descripción'), size: ColumnSize.L),
                DataColumn2(label: Text('Moneda')),
                DataColumn2(label: Text('Monto'), numeric: true),
                DataColumn2(label: Text('Pagado'), numeric: true),
                DataColumn2(label: Text('Saldo'), numeric: true),
                DataColumn2(label: Text('Vence')),
                DataColumn2(label: Text('Estado')),
                DataColumn2(label: Text('')),
              ],
              rows: items.map((ReceivablePayable item) {
                return DataRow2(
                  cells: <DataCell>[
                    DataCell(Text(item.description)),
                    DataCell(Text(item.currencyCode)),
                    DataCell(Text(item.amount.toStringAsFixed(2))),
                    DataCell(Text(item.amountPaid.toStringAsFixed(2))),
                    DataCell(Text(item.balanceDue.toStringAsFixed(2))),
                    DataCell(Text(dateFormat.format(item.dueDate))),
                    DataCell(Chip(
                      label: Text(item.status, style: const TextStyle(fontSize: 11)),
                      backgroundColor: _statusColor(item.status).withValues(alpha: 0.15),
                      labelStyle: TextStyle(color: _statusColor(item.status)),
                      visualDensity: VisualDensity.compact,
                    )),
                    DataCell(
                      item.status == 'pagado'
                          ? const SizedBox.shrink()
                          : TextButton(
                        onPressed: () => _showPaymentDialog(context, ref, item),
                        child: const Text('Cobrar'),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
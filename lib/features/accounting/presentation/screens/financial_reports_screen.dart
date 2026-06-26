import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/excel_export_service.dart';
import '../../../../core/services/file_save_service.dart';
import '../../../../core/services/pdf_export_service.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/financial_summary.dart';
import '../providers/accounting_providers.dart';

enum _ReportType { balanceSheet, incomeStatement }

class FinancialReportsScreen extends ConsumerStatefulWidget {
  const FinancialReportsScreen({super.key});

  @override
  ConsumerState<FinancialReportsScreen> createState() =>
      _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends ConsumerState<FinancialReportsScreen> {
  _ReportType _reportType = _ReportType.balanceSheet;
  bool _isExporting = false;

  static const PdfExportService _pdfService = PdfExportService();
  static const ExcelExportService _excelService = ExcelExportService();
  static const FileSaveService _fileSaveService = FileSaveService();

  Future<List<AccountBalanceLine>> _loadReport() async {
    final DateRange range = ref.read(selectedDateRangeProvider);
    final result = _reportType == _ReportType.balanceSheet
        ? await ref.read(accountingRepositoryProvider).getBalanceSheet(range.end)
        : await ref
        .read(accountingRepositoryProvider)
        .getIncomeStatement(range.start, range.end);

    return result.when(
      success: (List<AccountBalanceLine> data) => data,
      failure: (failure) => throw Exception(failure.message),
    );
  }

  Future<void> _export(List<AccountBalanceLine> lines, bool asPdf) async {
    setState(() => _isExporting = true);
    try {
      final String title = _reportType == _ReportType.balanceSheet
          ? 'Balance General'
          : 'Estado de Resultados';
      final DateRange range = ref.read(selectedDateRangeProvider);
      final String subtitle =
          'Periodo: ${range.start.day}/${range.start.month}/${range.start.year} '
          '- ${range.end.day}/${range.end.month}/${range.end.year}';

      final List<String> headers = <String>['Código', 'Cuenta', 'Saldo'];
      final List<List<String>> rows = lines
          .map((AccountBalanceLine l) => <String>[
        l.accountCode,
        l.accountName,
        l.balance.toStringAsFixed(2),
      ])
          .toList();

      if (asPdf) {
        final bytes = await _pdfService.buildTableReport(
          title: title,
          subtitle: subtitle,
          headers: headers,
          rows: rows,
          footerNote: 'Generado automáticamente por ERP Suite',
        );
        await _fileSaveService.saveAndShare(
          bytes: bytes,
          fileName: '${title.replaceAll(' ', '_')}.pdf',
          mimeType: 'application/pdf',
        );
      } else {
        final bytes = _excelService.buildSheet(
          sheetName: title,
          title: '$title — $subtitle',
          headers: headers,
          rows: lines
              .map((AccountBalanceLine l) =>
          <dynamic>[l.accountCode, l.accountName, l.balance])
              .toList(),
        );
        await _fileSaveService.saveAndShare(
          bytes: bytes,
          fileName: '${title.replaceAll(' ', '_')}.xlsx',
          mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes financieros')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SegmentedButton<_ReportType>(
              segments: const <ButtonSegment<_ReportType>>[
                ButtonSegment<_ReportType>(
                  value: _ReportType.balanceSheet,
                  label: Text('Balance general'),
                ),
                ButtonSegment<_ReportType>(
                  value: _ReportType.incomeStatement,
                  label: Text('Estado de resultados'),
                ),
              ],
              selected: <_ReportType>{_reportType},
              onSelectionChanged: (Set<_ReportType> v) =>
                  setState(() => _reportType = v.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: FutureBuilder<List<AccountBalanceLine>>(
                future: _loadReport(),
                builder: (BuildContext context, AsyncSnapshot<List<AccountBalanceLine>> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingIndicator();
                  }
                  if (snapshot.hasError) {
                    return ErrorView(
                      message: 'No se pudo generar el reporte.',
                      onRetry: () => setState(() {}),
                    );
                  }
                  final List<AccountBalanceLine> lines = snapshot.data ?? <AccountBalanceLine>[];
                  if (lines.isEmpty) {
                    return const Center(child: Text('Sin datos para este periodo.'));
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: ListView.separated(
                          itemCount: lines.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (BuildContext context, int index) {
                            final AccountBalanceLine line = lines[index];
                            return ListTile(
                              title: Text(line.accountName),
                              subtitle: Text(line.accountCode),
                              trailing: Text(
                                line.balance.toStringAsFixed(2),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppButton(
                              label: 'Exportar PDF',
                              icon: Icons.picture_as_pdf_outlined,
                              isLoading: _isExporting,
                              onPressed: () => _export(lines, true),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              label: 'Exportar Excel',
                              icon: Icons.table_chart_outlined,
                              variant: AppButtonVariant.outlined,
                              isLoading: _isExporting,
                              onPressed: () => _export(lines, false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
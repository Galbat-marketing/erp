import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/excel_export_service.dart';
import '../../../../core/services/file_save_service.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/sales_report.dart';
import '../providers/sales_providers.dart';

enum _ReportTab { bySeller, byProduct }

class SalesReportsScreen extends ConsumerStatefulWidget {
  const SalesReportsScreen({super.key});

  @override
  ConsumerState<SalesReportsScreen> createState() => _SalesReportsScreenState();
}

class _SalesReportsScreenState extends ConsumerState<SalesReportsScreen> {
  _ReportTab _tab = _ReportTab.bySeller;
  bool _isExporting = false;

  static const ExcelExportService _excelService = ExcelExportService();
  static const FileSaveService _fileSaveService = FileSaveService();

  Future<void> _exportBySeller(List<SalesBySeller> data) async {
    setState(() => _isExporting = true);
    try {
      final bytes = _excelService.buildSheet(
        sheetName: 'Ventas por vendedor',
        title: 'Ventas por vendedor',
        headers: <String>['Vendedor', '# Ventas', 'Total'],
        rows: data
            .map((SalesBySeller s) => <dynamic>[s.sellerName, s.totalSales, s.totalAmount])
            .toList(),
      );
      await _fileSaveService.saveAndShare(
        bytes: bytes,
        fileName: 'Ventas_por_vendedor.xlsx',
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportByProduct(List<SalesByProduct> data) async {
    setState(() => _isExporting = true);
    try {
      final bytes = _excelService.buildSheet(
        sheetName: 'Ventas por producto',
        title: 'Ventas por producto',
        headers: <String>['Producto', 'Cantidad', 'Total'],
        rows: data
            .map((SalesByProduct p) =>
        <dynamic>[p.productName, p.totalQuantity, p.totalAmount])
            .toList(),
      );
      await _fileSaveService.saveAndShare(
        bytes: bytes,
        fileName: 'Ventas_por_producto.xlsx',
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<SalesBySeller>> bySellerAsync = ref.watch(salesBySellerProvider);
    final AsyncValue<List<SalesByProduct>> byProductAsync = ref.watch(salesByProductProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reportes de ventas')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SegmentedButton<_ReportTab>(
              segments: const <ButtonSegment<_ReportTab>>[
                ButtonSegment<_ReportTab>(value: _ReportTab.bySeller, label: Text('Por vendedor')),
                ButtonSegment<_ReportTab>(value: _ReportTab.byProduct, label: Text('Por producto')),
              ],
              selected: <_ReportTab>{_tab},
              onSelectionChanged: (Set<_ReportTab> v) => setState(() => _tab = v.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: _tab == _ReportTab.bySeller
                  ? bySellerAsync.when(
                loading: () => const LoadingIndicator(),
                error: (Object e, StackTrace s) => ErrorView(
                  message: 'No se pudo cargar el reporte.',
                  onRetry: () => ref.invalidate(salesBySellerProvider),
                ),
                data: (List<SalesBySeller> data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: ListView.separated(
                        itemCount: data.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (BuildContext context, int index) {
                          final SalesBySeller s = data[index];
                          return ListTile(
                            title: Text(s.sellerName),
                            subtitle: Text('${s.totalSales} ventas'),
                            trailing: Text(s.totalAmount.toStringAsFixed(2)),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Exportar Excel',
                      icon: Icons.table_chart_outlined,
                      isLoading: _isExporting,
                      onPressed: () => _exportBySeller(data),
                    ),
                  ],
                ),
              )
                  : byProductAsync.when(
                loading: () => const LoadingIndicator(),
                error: (Object e, StackTrace s) => ErrorView(
                  message: 'No se pudo cargar el reporte.',
                  onRetry: () => ref.invalidate(salesByProductProvider),
                ),
                data: (List<SalesByProduct> data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: ListView.separated(
                        itemCount: data.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (BuildContext context, int index) {
                          final SalesByProduct p = data[index];
                          return ListTile(
                            title: Text(p.productName),
                            subtitle: Text('Cantidad: ${p.totalQuantity.toStringAsFixed(0)}'),
                            trailing: Text(p.totalAmount.toStringAsFixed(2)),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Exportar Excel',
                      icon: Icons.table_chart_outlined,
                      isLoading: _isExporting,
                      onPressed: () => _exportByProduct(data),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
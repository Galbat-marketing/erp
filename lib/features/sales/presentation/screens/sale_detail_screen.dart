import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/file_save_service.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/sale.dart';
import '../../domain/entities/sale_item.dart';
import '../providers/sales_providers.dart';
import '../widgets/invoice_pdf_preview.dart';

class SaleDetailScreen extends ConsumerStatefulWidget {
  const SaleDetailScreen({required this.saleId, super.key});

  final String saleId;

  @override
  ConsumerState<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends ConsumerState<SaleDetailScreen> {
  bool _isExporting = false;
  bool _isVoiding = false;

  static const InvoicePdfBuilder _invoiceBuilder = InvoicePdfBuilder();
  static const FileSaveService _fileSaveService = FileSaveService();

  bool _isMarkingPaid = false;

  Future<void> _markAsPaid(Sale sale) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Marcar como pagada'),
        content: Text(
          '¿Confirmar el cobro de ${sale.currencyCode} '
              '${sale.total.toStringAsFixed(2)} para la venta #${sale.saleNumber}?\n\n'
              'Se registrará el movimiento contable de CxC → Caja.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirmar cobro'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _isMarkingPaid = true);

    final result = await ref.read(salesRepositoryProvider).markSaleAsPaid(sale.id);

    if (mounted) setState(() => _isMarkingPaid = false);

    result.when(
      success: (_) {
        ref.invalidate(salesProvider);
        ref.invalidate(saleDetailProvider(widget.saleId));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Venta marcada como pagada.')),
          );
        }
      },
      failure: (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
        }
      },
    );
  }

  Future<void> _exportInvoice(Sale sale) async {
    setState(() => _isExporting = true);
    try {
      final bytes = await _invoiceBuilder.build(sale);
      await _fileSaveService.saveAndShare(
        bytes: bytes,
        fileName: 'Factura_${sale.saleNumber}.pdf',
        mimeType: 'application/pdf',
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _voidSale(Sale sale) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Anular venta'),
        content: const Text(
          'Esto revertirá el asiento contable asociado. ¿Continuar?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Anular'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isVoiding = true);
    final result = await ref.read(voidSaleUseCaseProvider).call(sale.id);
    if (mounted) setState(() => _isVoiding = false);

    result.when(
      success: (_) {
        ref.invalidate(salesProvider);
        ref.invalidate(saleDetailProvider(widget.saleId));
        if (mounted) Navigator.of(context).pop();
      },
      failure: (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Sale> saleAsync = ref.watch(saleDetailProvider(widget.saleId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de venta')),
      body: saleAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudo cargar la venta: $error',
          onRetry: () => ref.invalidate(saleDetailProvider(widget.saleId)),
        ),
        data: (Sale sale) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            Text(
              'Venta #${sale.saleNumber}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Cliente: ${sale.customerName ?? sale.customerId}'),
            Text('Vendedor: ${sale.sellerName ?? sale.sellerId}'),
            Text('Estado: ${sale.status.displayName}'),
            Text('Método de pago: ${sale.paymentMethod.displayName}'),
            Text(sale.isPaid ? 'Pagada' : 'Pendiente de pago'),
            const Divider(height: AppSpacing.xl),
            ...sale.items.map(
                  (SaleItem item) => ListTile(
                title: Text(item.product?.name ?? item.productId),
                subtitle: Text(
                  '${item.quantity.toStringAsFixed(2)} x '
                      '${item.unitPrice.toStringAsFixed(2)}',
                ),
                trailing: Text(item.lineTotal.toStringAsFixed(2)),
              ),
            ),
            if (!sale.isPaid && sale.status.value != 'anulada') ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Card(
                color: Colors.orange.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.pending_outlined, color: Colors.orange),
                      const SizedBox(width: AppSpacing.sm),
                      const Expanded(
                        child: Text(
                          'Esta venta está pendiente de pago.',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Marcar como pagada',
                icon: Icons.check_circle_outline_rounded,
                isLoading: _isMarkingPaid,
                onPressed: _isMarkingPaid ? null : () => _markAsPaid(sale),
              ),
            ],
            const Divider(height: AppSpacing.xl),
            Text(
              'Total: ${sale.currencyCode} ${sale.total.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Descargar factura PDF',
              icon: Icons.picture_as_pdf_outlined,
              isLoading: _isExporting,
              onPressed: _isExporting ? null : () => _exportInvoice(sale),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (sale.status.value != 'anulada')
              AppButton(
                label: 'Anular venta',
                icon: Icons.cancel_outlined,
                variant: AppButtonVariant.outlined,
                isLoading: _isVoiding,
                onPressed: _isVoiding ? null : () => _voidSale(sale),
              ),
          ],
        ),
      ),
    );
  }
}
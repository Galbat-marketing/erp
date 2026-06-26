import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/sale.dart';
import '../../domain/entities/sale_item.dart';

/// Genera el documento PDF de una factura individual. Distinto del
/// `PdfExportService` genérico (que sirve para reportes tabulares),
/// porque una factura tiene un layout propio de encabezado/totales.
class InvoicePdfBuilder {
  const InvoicePdfBuilder();

  Future<Uint8List> build(Sale sale) async {
    final pw.Document doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: <pw.Widget>[
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text(
                        'FACTURA',
                        style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text('No. ${sale.saleNumber}'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: <pw.Widget>[
                      pw.Text('Fecha: ${sale.saleDate.day}/${sale.saleDate.month}/${sale.saleDate.year}'),
                      pw.Text('Moneda: ${sale.currencyCode}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Text('Cliente', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(sale.customerName ?? sale.customerId),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),
              pw.TableHelper.fromTextArray(
                headers: <String>['Producto', 'Cantidad', 'Precio unit.', 'Total'],
                data: sale.items.map((SaleItem item) {
                  return <String>[
                    item.product?.name ?? item.productId,
                    item.quantity.toStringAsFixed(2),
                    item.unitPrice.toStringAsFixed(2),
                    item.lineTotal.toStringAsFixed(2),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              ),
              pw.SizedBox(height: 16),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: <pw.Widget>[
                    pw.Text('Subtotal: ${sale.subtotal.toStringAsFixed(2)}'),
                    pw.Text('Impuestos: ${sale.taxAmount.toStringAsFixed(2)}'),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'TOTAL: ${sale.currencyCode} ${sale.total.toStringAsFixed(2)}',
                      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Text('Método de pago: ${sale.paymentMethod.displayName}'),
              pw.Text(sale.isPaid ? 'Estado: Pagada' : 'Estado: Pendiente de pago'),
              if (sale.notes != null && sale.notes!.isNotEmpty) ...<pw.Widget>[
                pw.SizedBox(height: 12),
                pw.Text('Notas: ${sale.notes}'),
              ],
            ],
          );
        },
      ),
    );

    return doc.save();
  }
}
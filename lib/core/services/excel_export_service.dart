import 'dart:typed_data';

import 'package:excel/excel.dart';

/// Servicio genérico de generación de archivos .xlsx para reportes
/// tabulares. Reutilizable por Contabilidad, Ventas e Inventario.
class ExcelExportService {
  const ExcelExportService();

  Uint8List buildSheet({
    required String sheetName,
    required List<String> headers,
    required List<List<dynamic>> rows,
    String? title,
  }) {
    final Excel excel = Excel.createExcel();
    final Sheet sheet = excel[sheetName];
    excel.delete('Sheet1');

    int rowIndex = 0;

    if (title != null) {
      final CellStyle titleStyle = CellStyle(
        bold: true,
        fontSize: 14,
      );
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        ..value = TextCellValue(title)
        ..cellStyle = titleStyle;
      rowIndex += 2;
    }

    final CellStyle headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#1B2A4A'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
    );

    for (int col = 0; col < headers.length; col++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex))
        ..value = TextCellValue(headers[col])
        ..cellStyle = headerStyle;
    }
    rowIndex++;

    for (final List<dynamic> row in rows) {
      for (int col = 0; col < row.length; col++) {
        final dynamic value = row[col];
        final CellIndex index =
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex);
        if (value is num) {
          sheet.cell(index).value = DoubleCellValue(value.toDouble());
        } else {
          sheet.cell(index).value = TextCellValue(value?.toString() ?? '');
        }
      }
      rowIndex++;
    }

    for (int col = 0; col < headers.length; col++) {
      sheet.setColumnAutoFit(col);
    }

    final List<int>? bytes = excel.save();
    if (bytes == null) {
      throw StateError('No se pudo generar el archivo Excel.');
    }
    return Uint8List.fromList(bytes);
  }
}
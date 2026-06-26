import '../../domain/entities/journal_entry.dart';
import '../../domain/entities/journal_entry_line.dart';
import 'journal_entry_line_model.dart';

class JournalEntryModel extends JournalEntry {
  const JournalEntryModel({
    required super.id,
    required super.entryNumber,
    required super.entryDate,
    required super.description,
    required super.currencyCode,
    required super.exchangeRate,
    required super.createdBy,
    required super.isVoided,
    required super.lines,
    super.reference,
  });

  /// Espera una fila de `journal_entries` con
  /// `*, journal_entry_lines(*, accounts(*))` embebido.
  factory JournalEntryModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawLines =
        (json['journal_entry_lines'] as List<dynamic>?) ?? <dynamic>[];

    final List<JournalEntryLine> lines = rawLines
        .map((dynamic l) =>
        JournalEntryLineModel.fromJson(l as Map<String, dynamic>))
        .toList();

    return JournalEntryModel(
      id: json['id'] as String,
      entryNumber: json['entry_number'] as int,
      entryDate: DateTime.parse(json['entry_date'] as String),
      description: json['description'] as String,
      currencyCode: json['currency_code'] as String,
      exchangeRate: (json['exchange_rate'] as num).toDouble(),
      createdBy: json['created_by'] as String,
      isVoided: json['is_voided'] as bool,
      reference: json['reference'] as String?,
      lines: lines,
    );
  }
}
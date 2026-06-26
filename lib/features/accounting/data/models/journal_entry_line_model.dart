import '../../domain/entities/journal_entry_line.dart';
import 'account_model.dart';

class JournalEntryLineModel extends JournalEntryLine {
  const JournalEntryLineModel({
    required super.accountId,
    required super.debit,
    required super.credit,
    super.account,
    super.memo,
  });

  /// Espera una fila de `journal_entry_lines`, opcionalmente con el join
  /// embebido a `accounts` (cuando se selecciona `*, accounts(*)`).
  factory JournalEntryLineModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? accountJson =
    json['accounts'] as Map<String, dynamic>?;

    return JournalEntryLineModel(
      accountId: json['account_id'] as String,
      debit: (json['debit'] as num).toDouble(),
      credit: (json['credit'] as num).toDouble(),
      memo: json['memo'] as String?,
      account: accountJson != null ? AccountModel.fromJson(accountJson) : null,
    );
  }
}
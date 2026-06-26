import 'package:equatable/equatable.dart';

import 'account.dart';

/// Línea de un asiento contable (debe o haber, nunca ambos).
class JournalEntryLine extends Equatable {
  const JournalEntryLine({
    required this.accountId,
    required this.debit,
    required this.credit,
    this.account,
    this.memo,
  });

  final String accountId;
  final double debit;
  final double credit;
  final Account? account;
  final String? memo;

  bool get isDebit => debit > 0;

  Map<String, dynamic> toRpcJson() {
    return <String, dynamic>{
      'account_id': accountId,
      'debit': debit,
      'credit': credit,
      'memo': memo,
    };
  }

  @override
  List<Object?> get props =>
      <Object?>[accountId, debit, credit, account, memo];
}
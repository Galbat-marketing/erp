import '../../domain/entities/financial_summary.dart';

class FinancialSummaryModel extends FinancialSummary {
  const FinancialSummaryModel({
    required super.totalIncome,
    required super.totalExpense,
    required super.netResult,
    required super.totalReceivable,
    required super.totalPayable,
  });

  /// La RPC `get_financial_summary` devuelve una sola fila.
  factory FinancialSummaryModel.fromJson(Map<String, dynamic> json) {
    return FinancialSummaryModel(
      totalIncome: (json['total_income'] as num).toDouble(),
      totalExpense: (json['total_expense'] as num).toDouble(),
      netResult: (json['net_result'] as num).toDouble(),
      totalReceivable: (json['total_receivable'] as num).toDouble(),
      totalPayable: (json['total_payable'] as num).toDouble(),
    );
  }
}

class AccountBalanceLineModel extends AccountBalanceLine {
  const AccountBalanceLineModel({
    required super.accountId,
    required super.accountCode,
    required super.accountName,
    required super.balance,
  });

  /// Filas de `get_balance_sheet` / `get_income_statement`.
  factory AccountBalanceLineModel.fromJson(Map<String, dynamic> json) {
    // Determina cuál columna usar según qué RPC llamó a este constructor.
    final num balance = (json['balance_base'] as num?) ??
        (json['total_base'] as num?) ??
        0;

    return AccountBalanceLineModel(
      accountId: json['account_id'] as String,
      accountCode: json['account_code'] as String,
      accountName: json['account_name'] as String,
      balance: balance.toDouble(),
    );
  }
}

class ReceivablePayableModel extends ReceivablePayable {
  const ReceivablePayableModel({
    required super.id,
    required super.description,
    required super.currencyCode,
    required super.amount,
    required super.amountPaid,
    required super.dueDate,
    required super.status,
  });

  factory ReceivablePayableModel.fromJson(Map<String, dynamic> json) {
    return ReceivablePayableModel(
      id: json['id'] as String,
      description: json['description'] as String,
      currencyCode: json['currency_code'] as String,
      amount: (json['amount'] as num).toDouble(),
      amountPaid: (json['amount_paid'] as num).toDouble(),
      dueDate: DateTime.parse(json['due_date'] as String),
      status: json['status'] as String,
    );
  }
}
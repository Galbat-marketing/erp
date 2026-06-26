import 'package:equatable/equatable.dart';

class FinancialSummary extends Equatable {
  const FinancialSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.netResult,
    required this.totalReceivable,
    required this.totalPayable,
  });

  final double totalIncome;
  final double totalExpense;
  final double netResult;
  final double totalReceivable;
  final double totalPayable;

  @override
  List<Object?> get props => <Object?>[
    totalIncome,
    totalExpense,
    netResult,
    totalReceivable,
    totalPayable,
  ];
}

/// Línea de balance general o estado de resultados (salida de las RPCs
/// `get_balance_sheet` / `get_income_statement`).
class AccountBalanceLine extends Equatable {
  const AccountBalanceLine({
    required this.accountId,
    required this.accountCode,
    required this.accountName,
    required this.balance,
  });

  final String accountId;
  final String accountCode;
  final String accountName;
  final double balance;

  @override
  List<Object?> get props =>
      <Object?>[accountId, accountCode, accountName, balance];
}

/// Cuenta por cobrar/pagar (estructura compartida).
class ReceivablePayable extends Equatable {
  const ReceivablePayable({
    required this.id,
    required this.description,
    required this.currencyCode,
    required this.amount,
    required this.amountPaid,
    required this.dueDate,
    required this.status,
  });

  final String id;
  final String description;
  final String currencyCode;
  final double amount;
  final double amountPaid;
  final DateTime dueDate;
  final String status; // 'pendiente' | 'parcial' | 'pagado' | 'vencido'

  double get balanceDue => amount - amountPaid;
  bool get isOverdue => status == 'vencido';

  @override
  List<Object?> get props => <Object?>[
    id,
    description,
    currencyCode,
    amount,
    amountPaid,
    dueDate,
    status,
  ];
}
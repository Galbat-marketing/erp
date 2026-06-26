import 'package:equatable/equatable.dart';

import 'journal_entry_line.dart';

class JournalEntry extends Equatable {
  const JournalEntry({
    required this.id,
    required this.entryNumber,
    required this.entryDate,
    required this.description,
    required this.currencyCode,
    required this.exchangeRate,
    required this.createdBy,
    required this.isVoided,
    required this.lines,
    this.reference,
  });

  final String id;
  final int entryNumber;
  final DateTime entryDate;
  final String description;
  final String currencyCode;
  final double exchangeRate;
  final String createdBy;
  final bool isVoided;
  final List<JournalEntryLine> lines;
  final String? reference;

  double get totalDebit =>
      lines.fold<double>(0, (double sum, JournalEntryLine l) => sum + l.debit);

  double get totalCredit =>
      lines.fold<double>(0, (double sum, JournalEntryLine l) => sum + l.credit);

  bool get isBalanced => (totalDebit - totalCredit).abs() < 0.005;

  @override
  List<Object?> get props => <Object?>[
    id,
    entryNumber,
    entryDate,
    description,
    currencyCode,
    exchangeRate,
    createdBy,
    isVoided,
    lines,
    reference,
  ];
}
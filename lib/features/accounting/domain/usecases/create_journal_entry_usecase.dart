import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/journal_entry_line.dart';
import '../repositories/accounting_repository.dart';

class CreateJournalEntryUseCase {
  const CreateJournalEntryUseCase(this._repository);

  final AccountingRepository _repository;

  Future<Result<String>> call({
    required DateTime entryDate,
    required String description,
    required String currencyCode,
    required double exchangeRate,
    required List<JournalEntryLine> lines,
    String? reference,
  }) {
    final double totalDebit =
    lines.fold<double>(0, (double sum, JournalEntryLine l) => sum + l.debit);
    final double totalCredit =
    lines.fold<double>(0, (double sum, JournalEntryLine l) => sum + l.credit);

    if (lines.length < 2) {
      return Future<Result<String>>.value(
        const Error<String>(
          ValidationFailure('Un asiento requiere al menos dos líneas (debe y haber).'),
        ),
      );
    }

    if ((totalDebit - totalCredit).abs() >= 0.005) {
      return Future<Result<String>>.value(
        const Error<String>(
          ValidationFailure('El asiento no está balanceado: el debe debe igualar al haber.'),
        ),
      );
    }

    return _repository.createJournalEntry(
      entryDate: entryDate,
      description: description,
      currencyCode: currencyCode,
      exchangeRate: exchangeRate,
      lines: lines,
      reference: reference,
    );
  }
}
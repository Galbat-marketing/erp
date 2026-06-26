import '../../../../core/utils/result.dart';
import '../entities/journal_entry.dart';
import '../repositories/accounting_repository.dart';

class GetJournalEntriesUseCase {
  const GetJournalEntriesUseCase(this._repository);

  final AccountingRepository _repository;

  Future<Result<List<JournalEntry>>> call({
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) {
    return _repository.getJournalEntries(from: from, to: to, limit: limit);
  }
}
import '../../../../core/utils/result.dart';
import '../entities/financial_summary.dart';
import '../repositories/accounting_repository.dart';

class GetFinancialSummaryUseCase {
  const GetFinancialSummaryUseCase(this._repository);

  final AccountingRepository _repository;

  Future<Result<FinancialSummary>> call(DateTime startDate, DateTime endDate) {
    return _repository.getFinancialSummary(startDate, endDate);
  }
}
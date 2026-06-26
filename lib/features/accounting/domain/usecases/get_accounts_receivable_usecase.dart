import '../../../../core/utils/result.dart';
import '../entities/financial_summary.dart';
import '../repositories/accounting_repository.dart';

class GetAccountsReceivableUseCase {
  const GetAccountsReceivableUseCase(this._repository);

  final AccountingRepository _repository;

  Future<Result<List<ReceivablePayable>>> call() =>
      _repository.getAccountsReceivable();
}
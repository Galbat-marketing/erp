import '../../../../core/utils/result.dart';
import '../entities/financial_summary.dart';
import '../repositories/accounting_repository.dart';

class GetAccountsPayableUseCase {
  const GetAccountsPayableUseCase(this._repository);

  final AccountingRepository _repository;

  Future<Result<List<ReceivablePayable>>> call() =>
      _repository.getAccountsPayable();
}
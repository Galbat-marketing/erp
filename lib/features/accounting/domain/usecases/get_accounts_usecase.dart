import '../../../../core/utils/result.dart';
import '../entities/account.dart';
import '../repositories/accounting_repository.dart';

class GetAccountsUseCase {
  const GetAccountsUseCase(this._repository);

  final AccountingRepository _repository;

  Future<Result<List<Account>>> call() => _repository.getAccounts();
}
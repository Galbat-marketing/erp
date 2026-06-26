import '../../../../core/utils/result.dart';
import '../entities/exchange_rate.dart';
import '../repositories/accounting_repository.dart';

class GetExchangeRatesUseCase {
  const GetExchangeRatesUseCase(this._repository);

  final AccountingRepository _repository;

  Future<Result<List<ExchangeRate>>> call() =>
      _repository.getLatestExchangeRates();
}
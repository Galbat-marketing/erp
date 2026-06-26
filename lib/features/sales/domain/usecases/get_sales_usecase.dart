import '../../../../core/utils/result.dart';
import '../entities/sale.dart';
import '../repositories/sales_repository.dart';

class GetSalesUseCase {
  const GetSalesUseCase(this._repository);

  final SalesRepository _repository;

  Future<Result<List<Sale>>> call({DateTime? from, DateTime? to, int limit = 100}) {
    return _repository.getSales(from: from, to: to, limit: limit);
  }
}
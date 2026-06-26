import '../../../../core/utils/result.dart';
import '../repositories/sales_repository.dart';

class VoidSaleUseCase {
  const VoidSaleUseCase(this._repository);

  final SalesRepository _repository;

  Future<Result<void>> call(String saleId) => _repository.voidSale(saleId);
}
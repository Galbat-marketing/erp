import '../../../../core/utils/result.dart';
import '../entities/inventory_product.dart';
import '../repositories/inventory_repository.dart';

class GetInventoryProductsUseCase {
  const GetInventoryProductsUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<List<InventoryProduct>>> call() => _repository.getProducts();
}
import '../../../../core/utils/result.dart';
import '../entities/supplier.dart';
import '../repositories/inventory_repository.dart';

class GetSuppliersUseCase {
  const GetSuppliersUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<List<Supplier>>> call() => _repository.getSuppliers();
}
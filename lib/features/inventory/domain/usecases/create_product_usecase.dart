import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/inventory_repository.dart';

class CreateProductUseCase {
  const CreateProductUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<String>> call({
    required String sku,
    required String name,
    required double unitPrice,
    required double costPrice,
    required String currencyCode,
    required String unitOfMeasure,
    required double reorderPoint,
    String? categoryId,
    String? supplierId,
    double initialStock = 0,
  }) {
    if (sku.trim().isEmpty) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('El SKU es obligatorio.')),
      );
    }
    if (name.trim().isEmpty) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('El nombre es obligatorio.')),
      );
    }
    if (unitPrice < 0 || costPrice < 0) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('Los precios no pueden ser negativos.')),
      );
    }

    return _repository.createProduct(
      sku: sku.trim(),
      name: name.trim(),
      unitPrice: unitPrice,
      costPrice: costPrice,
      currencyCode: currencyCode,
      unitOfMeasure: unitOfMeasure,
      reorderPoint: reorderPoint,
      categoryId: categoryId,
      supplierId: supplierId,
      initialStock: initialStock,
    );
  }
}
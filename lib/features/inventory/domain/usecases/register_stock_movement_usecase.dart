import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/movement_type.dart';
import '../repositories/inventory_repository.dart';

class RegisterStockMovementUseCase {
  const RegisterStockMovementUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<String>> call({
    required String productId,
    required MovementType movementType,
    required double quantity,
    double? unitCost,
    String? reference,
    String? notes,
  }) {
    if (quantity <= 0) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('La cantidad debe ser mayor a cero.')),
      );
    }

    return _repository.registerStockMovement(
      productId: productId,
      movementType: movementType,
      quantity: quantity,
      unitCost: unitCost,
      reference: reference,
      notes: notes,
    );
  }
}
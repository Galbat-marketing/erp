import '../../../../core/utils/result.dart';
import '../entities/stock_movement.dart';
import '../repositories/inventory_repository.dart';

class GetMovementHistoryUseCase {
  const GetMovementHistoryUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<List<StockMovement>>> call({String? productId, int limit = 100}) {
    return _repository.getMovementHistory(productId: productId, limit: limit);
  }
}
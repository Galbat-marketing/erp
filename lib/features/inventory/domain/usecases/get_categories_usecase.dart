import '../../../../core/utils/result.dart';
import '../entities/category.dart';
import '../repositories/inventory_repository.dart';

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<List<Category>>> call() => _repository.getCategories();
}
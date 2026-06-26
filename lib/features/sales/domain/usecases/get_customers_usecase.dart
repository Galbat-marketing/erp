import '../../../../core/utils/result.dart';
import '../entities/customer.dart';
import '../repositories/sales_repository.dart';

class GetCustomersUseCase {
  const GetCustomersUseCase(this._repository);

  final SalesRepository _repository;

  Future<Result<List<Customer>>> call() => _repository.getCustomers();
}
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/customer_status.dart';
import '../repositories/sales_repository.dart';

class CreateCustomerUseCase {
  const CreateCustomerUseCase(this._repository);

  final SalesRepository _repository;

  Future<Result<String>> call({
    required String fullName,
    String? email,
    String? phone,
    String? taxId,
    String? address,
    String? notes,
    CustomerStatus status = CustomerStatus.prospecto,
    String? assignedTo,
  }) {
    if (fullName.trim().isEmpty) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('El nombre del cliente es obligatorio.')),
      );
    }
    return _repository.createCustomer(
      fullName: fullName.trim(),
      email: email,
      phone: phone,
      taxId: taxId,
      address: address,
      notes: notes,
      status: status,
      assignedTo: assignedTo,
    );
  }
}
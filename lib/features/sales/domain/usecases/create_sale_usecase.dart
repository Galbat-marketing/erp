import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/payment_method.dart';
import '../entities/sale_item.dart';
import '../repositories/sales_repository.dart';

class CreateSaleUseCase {
  const CreateSaleUseCase(this._repository);

  final SalesRepository _repository;

  Future<Result<String>> call({
    required String customerId,
    required DateTime saleDate,
    required String currencyCode,
    required double exchangeRate,
    required PaymentMethod paymentMethod,
    required bool isPaid,
    required List<SaleItem> items,
    DateTime? dueDate,
    String? notes,
  }) {
    if (items.isEmpty) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('La venta debe tener al menos un producto.')),
      );
    }
    if (items.any((SaleItem i) => i.quantity <= 0)) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('Las cantidades deben ser mayores a cero.')),
      );
    }

    return _repository.createSale(
      customerId: customerId,
      saleDate: saleDate,
      currencyCode: currencyCode,
      exchangeRate: exchangeRate,
      paymentMethod: paymentMethod,
      isPaid: isPaid,
      items: items,
      dueDate: dueDate,
      notes: notes,
    );
  }
}
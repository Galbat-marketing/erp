import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_status.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/product_ref.dart';
import '../../domain/entities/sale.dart';
import '../../domain/entities/sale_item.dart';
import '../../domain/entities/sales_report.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_remote_datasource.dart';
import '../models/customer_model.dart';

class SalesRepositoryImpl implements SalesRepository {
  SalesRepositoryImpl(this._remote, {required String Function() currentUserId})
      : _currentUserId = currentUserId;

  final SalesRemoteDataSource _remote;
  final String Function() _currentUserId;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } on ServerException catch (e) {
      return Error<T>(ServerFailure(e.message));
    } on AppAuthException  catch (e) {
      return Error<T>(AuthFailure(e.message));
    } catch (_) {
      return Error<T>(const UnknownFailure());
    }
  }

  @override
  Future<Result<List<Customer>>> getCustomers() =>
      _guard(() => _remote.getCustomers());

  @override
  Future<Result<String>> createCustomer({
    required String fullName,
    String? email,
    String? phone,
    String? taxId,
    String? address,
    String? notes,
    CustomerStatus status = CustomerStatus.prospecto,
    String? assignedTo,
  }) {
    final CustomerModel draft = CustomerModel(
      id: '',
      fullName: fullName,
      status: status,
      createdAt: DateTime.now(),
      email: email,
      phone: phone,
      taxId: taxId,
      address: address,
      notes: notes,
      assignedTo: assignedTo,
    );
    return _guard(
          () => _remote.createCustomer(
        draft.toInsertJson(createdBy: _currentUserId()),
      ),
    );
  }

  @override
  Future<Result<void>> updateCustomer(Customer customer) {
    final CustomerModel model = CustomerModel(
      id: customer.id,
      fullName: customer.fullName,
      status: customer.status,
      createdAt: customer.createdAt,
      email: customer.email,
      phone: customer.phone,
      taxId: customer.taxId,
      address: customer.address,
      notes: customer.notes,
      assignedTo: customer.assignedTo,
    );
    return _guard(() => _remote.updateCustomer(customer.id, model.toUpdateJson()));
  }

  @override
  Future<Result<List<ProductRef>>> getProducts() =>
      _guard(() => _remote.getProducts());

  @override
  Future<Result<List<Sale>>> getSales({
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) {
    return _guard(() => _remote.getSales(from: from, to: to, limit: limit));
  }

  @override
  Future<Result<Sale>> getSaleById(String id) =>
      _guard(() => _remote.getSaleById(id));

  @override
  Future<Result<String>> createSale({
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
    return _guard(() => _remote.createSale(
      customerId: customerId,
      saleDate: saleDate,
      currencyCode: currencyCode,
      exchangeRate: exchangeRate,
      paymentMethod: paymentMethod.value,
      isPaid: isPaid,
      dueDate: dueDate,
      notes: notes,
      items: items.map((SaleItem i) => i.toRpcJson()).toList(),
    ));
  }

  @override
  Future<Result<void>> voidSale(String saleId) =>
      _guard(() => _remote.voidSale(saleId));

  @override
  Future<Result<List<SalesBySeller>>> getSalesBySeller(
      DateTime start,
      DateTime end,
      ) =>
      _guard(() => _remote.getSalesBySeller(start, end));

  @override
  Future<Result<List<SalesByProduct>>> getSalesByProduct(
      DateTime start,
      DateTime end,
      ) =>
      _guard(() => _remote.getSalesByProduct(start, end));

  @override
  Future<Result<List<SalesTimeseriesPoint>>> getSalesTimeseries(
      DateTime start,
      DateTime end,
      ) =>
      _guard(() => _remote.getSalesTimeseries(start, end));

  @override
  Future<Result<void>> markSaleAsPaid(String saleId) =>
      _guard(() => _remote.markAsPaid(saleId));
}
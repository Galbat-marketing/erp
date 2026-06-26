import '../../../../core/utils/result.dart';
import '../entities/customer.dart';
import '../entities/customer_status.dart';
import '../entities/payment_method.dart';
import '../entities/product_ref.dart';
import '../entities/sale.dart';
import '../entities/sale_item.dart';
import '../entities/sales_report.dart';

abstract class SalesRepository {
  // Clientes
  Future<Result<List<Customer>>> getCustomers();
  Future<Result<void>> markSaleAsPaid(String saleId);
  Future<Result<String>> createCustomer({
    required String fullName,
    String? email,
    String? phone,
    String? taxId,
    String? address,
    String? notes,
    CustomerStatus status,
    String? assignedTo,
  });
  Future<Result<void>> updateCustomer(Customer customer);

  // Productos (referencia mínima para facturar)
  Future<Result<List<ProductRef>>> getProducts();

  // Ventas
  Future<Result<List<Sale>>> getSales({DateTime? from, DateTime? to, int limit});
  Future<Result<Sale>> getSaleById(String id);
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
  });
  Future<Result<void>> voidSale(String saleId);

  // Reportes
  Future<Result<List<SalesBySeller>>> getSalesBySeller(DateTime start, DateTime end);
  Future<Result<List<SalesByProduct>>> getSalesByProduct(DateTime start, DateTime end);
  Future<Result<List<SalesTimeseriesPoint>>> getSalesTimeseries(DateTime start, DateTime end);

}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/sales_remote_datasource.dart';
import '../../data/repositories/sales_repository_impl.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_status.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/product_ref.dart';
import '../../domain/entities/sale.dart';
import '../../domain/entities/sale_item.dart';
import '../../domain/entities/sales_report.dart';
import '../../domain/repositories/sales_repository.dart';
import '../../domain/usecases/create_customer_usecase.dart';
import '../../domain/usecases/create_sale_usecase.dart';
import '../../domain/usecases/get_customers_usecase.dart';
import '../../domain/usecases/get_sales_report_usecase.dart';
import '../../domain/usecases/get_sales_usecase.dart';
import '../../domain/usecases/void_sale_usecase.dart';

// --- Infraestructura ---

final Provider<SalesRemoteDataSource> salesRemoteDataSourceProvider =
Provider<SalesRemoteDataSource>(
      (Ref ref) => SalesRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final Provider<SalesRepository> salesRepositoryProvider =
Provider<SalesRepository>(
      (Ref ref) => SalesRepositoryImpl(
    ref.watch(salesRemoteDataSourceProvider),
    currentUserId: () => ref.read(supabaseClientProvider).auth.currentUser!.id,
  ),
);

// --- Usecases ---

final Provider<GetCustomersUseCase> getCustomersUseCaseProvider =
Provider<GetCustomersUseCase>(
      (Ref ref) => GetCustomersUseCase(ref.watch(salesRepositoryProvider)),
);

final Provider<CreateCustomerUseCase> createCustomerUseCaseProvider =
Provider<CreateCustomerUseCase>(
      (Ref ref) => CreateCustomerUseCase(ref.watch(salesRepositoryProvider)),
);

final Provider<CreateSaleUseCase> createSaleUseCaseProvider =
Provider<CreateSaleUseCase>(
      (Ref ref) => CreateSaleUseCase(ref.watch(salesRepositoryProvider)),
);

final Provider<GetSalesUseCase> getSalesUseCaseProvider =
Provider<GetSalesUseCase>(
      (Ref ref) => GetSalesUseCase(ref.watch(salesRepositoryProvider)),
);

final Provider<GetSalesReportUseCase> getSalesReportUseCaseProvider =
Provider<GetSalesReportUseCase>(
      (Ref ref) => GetSalesReportUseCase(ref.watch(salesRepositoryProvider)),
);

final Provider<VoidSaleUseCase> voidSaleUseCaseProvider =
Provider<VoidSaleUseCase>(
      (Ref ref) => VoidSaleUseCase(ref.watch(salesRepositoryProvider)),
);

// --- Catálogos ---

final FutureProvider<List<Customer>> customersProvider =
FutureProvider<List<Customer>>((Ref ref) async {
  final Result<List<Customer>> result =
  await ref.watch(getCustomersUseCaseProvider).call();
  return result.when(
    success: (List<Customer> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<ProductRef>> productsProvider =
FutureProvider<List<ProductRef>>((Ref ref) async {
  final Result<List<ProductRef>> result =
  await ref.watch(salesRepositoryProvider).getProducts();
  return result.when(
    success: (List<ProductRef> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

// --- Rango de fechas para reportes de ventas (independiente del contable) ---

class SalesDateRange {
  const SalesDateRange({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
}

final salesDateRangeProvider = NotifierProvider<SalesDateRangeNotifier, SalesDateRange>(
  SalesDateRangeNotifier.new,
);

class SalesDateRangeNotifier extends Notifier<SalesDateRange> {
  @override
  SalesDateRange build() {
    final DateTime now = DateTime.now();
    return SalesDateRange(
      start: DateTime(now.year, now.month),
      end: DateTime(now.year, now.month + 1, 0),
    );
  }

  void setRange(SalesDateRange range) => state = range;
}

final FutureProvider<List<Sale>> salesProvider =
FutureProvider<List<Sale>>((Ref ref) async {
  final SalesDateRange range = ref.watch(salesDateRangeProvider);
  final Result<List<Sale>> result = await ref.watch(getSalesUseCaseProvider).call(
    from: range.start,
    to: range.end,
  );
  return result.when(
    success: (List<Sale> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<SalesBySeller>> salesBySellerProvider =
FutureProvider<List<SalesBySeller>>((Ref ref) async {
  final SalesDateRange range = ref.watch(salesDateRangeProvider);
  final Result<List<SalesBySeller>> result =
  await ref.watch(getSalesReportUseCaseProvider).bySeller(range.start, range.end);
  return result.when(
    success: (List<SalesBySeller> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<SalesByProduct>> salesByProductProvider =
FutureProvider<List<SalesByProduct>>((Ref ref) async {
  final SalesDateRange range = ref.watch(salesDateRangeProvider);
  final Result<List<SalesByProduct>> result =
  await ref.watch(getSalesReportUseCaseProvider).byProduct(range.start, range.end);
  return result.when(
    success: (List<SalesByProduct> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<SalesTimeseriesPoint>> salesTimeseriesProvider =
FutureProvider<List<SalesTimeseriesPoint>>((Ref ref) async {
  final SalesDateRange range = ref.watch(salesDateRangeProvider);
  final Result<List<SalesTimeseriesPoint>> result =
  await ref.watch(getSalesReportUseCaseProvider).timeseries(range.start, range.end);
  return result.when(
    success: (List<SalesTimeseriesPoint> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

// --- Controlador: formulario de cliente ---

sealed class CustomerFormState {
  const CustomerFormState();
}

class CustomerFormIdle extends CustomerFormState {
  const CustomerFormIdle();
}

class CustomerFormSubmitting extends CustomerFormState {
  const CustomerFormSubmitting();
}

class CustomerFormSuccess extends CustomerFormState {
  const CustomerFormSuccess(this.customerId);
  final String customerId;
}

class CustomerFormError extends CustomerFormState {
  const CustomerFormError(this.message);
  final String message;
}

final NotifierProvider<CustomerFormController, CustomerFormState>
customerFormControllerProvider =
NotifierProvider<CustomerFormController, CustomerFormState>(
  CustomerFormController.new,
);

class CustomerFormController extends Notifier<CustomerFormState> {
  @override
  CustomerFormState build() => const CustomerFormIdle();

  Future<void> submit({
    required String fullName,
    String? email,
    String? phone,
    String? taxId,
    String? address,
    String? notes,
    CustomerStatus status = CustomerStatus.prospecto,
    bool assignToMe = true,
  }) async {
    state = const CustomerFormSubmitting();

    final String? currentUserId =
        ref.read(supabaseClientProvider).auth.currentUser?.id;

    final Result<String> result = await ref.read(createCustomerUseCaseProvider).call(
      fullName: fullName,
      email: email,
      phone: phone,
      taxId: taxId,
      address: address,
      notes: notes,
      status: status,
      assignedTo: assignToMe ? currentUserId : null,
    );

    state = result.when(
      success: CustomerFormSuccess.new,
      failure: (failure) => CustomerFormError(failure.message),
    );

    if (result.isSuccess) {
      ref.invalidate(customersProvider);
    }
  }

  void reset() => state = const CustomerFormIdle();
}

// --- Controlador: formulario de venta ---

sealed class SaleFormState {
  const SaleFormState();
}

class SaleFormIdle extends SaleFormState {
  const SaleFormIdle();
}

class SaleFormSubmitting extends SaleFormState {
  const SaleFormSubmitting();
}

class SaleFormSuccess extends SaleFormState {
  const SaleFormSuccess(this.saleId);
  final String saleId;
}

class SaleFormError extends SaleFormState {
  const SaleFormError(this.message);
  final String message;
}

final NotifierProvider<SaleFormController, SaleFormState>
saleFormControllerProvider =
NotifierProvider<SaleFormController, SaleFormState>(SaleFormController.new);

class SaleFormController extends Notifier<SaleFormState> {
  @override
  SaleFormState build() => const SaleFormIdle();

  Future<void> submit({
    required String customerId,
    required DateTime saleDate,
    required String currencyCode,
    required double exchangeRate,
    required PaymentMethod paymentMethod,
    required bool isPaid,
    required List<SaleItem> items,
    DateTime? dueDate,
    String? notes,
  }) async {
    state = const SaleFormSubmitting();

    final Result<String> result = await ref.read(createSaleUseCaseProvider).call(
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

    state = result.when(
      success: SaleFormSuccess.new,
      failure: (failure) => SaleFormError(failure.message),
    );

    if (result.isSuccess) {
      ref.invalidate(salesProvider);
    }
  }

  void reset() => state = const SaleFormIdle();
}
final saleDetailProvider = FutureProvider.family<Sale, String>(
      (Ref ref, String saleId) async {
    final Result<Sale> result =
    await ref.watch(salesRepositoryProvider).getSaleById(saleId);
    return result.when(
      success: (Sale data) => data,
      failure: (failure) => throw Exception(failure.message),
    );
  },
);
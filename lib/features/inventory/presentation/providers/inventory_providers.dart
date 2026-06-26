import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/inventory_remote_datasource.dart';
import '../../data/repositories/inventory_repository_impl.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/inventory_audit_entry.dart';
import '../../domain/entities/inventory_product.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/create_product_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/get_inventory_products_usecase.dart';
import '../../domain/usecases/get_low_stock_products_usecase.dart';
import '../../domain/usecases/get_movement_history_usecase.dart';
import '../../domain/usecases/get_suppliers_usecase.dart';
import '../../domain/usecases/register_stock_movement_usecase.dart';

// --- Infraestructura ---

final Provider<InventoryRemoteDataSource> inventoryRemoteDataSourceProvider =
Provider<InventoryRemoteDataSource>(
      (Ref ref) => InventoryRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final Provider<InventoryRepository> inventoryRepositoryProvider =
Provider<InventoryRepository>(
      (Ref ref) =>
      InventoryRepositoryImpl(ref.watch(inventoryRemoteDataSourceProvider)),
);

// --- Usecases ---

final Provider<GetInventoryProductsUseCase> getInventoryProductsUseCaseProvider =
Provider<GetInventoryProductsUseCase>(
      (Ref ref) =>
      GetInventoryProductsUseCase(ref.watch(inventoryRepositoryProvider)),
);

final Provider<CreateProductUseCase> createProductUseCaseProvider =
Provider<CreateProductUseCase>(
      (Ref ref) => CreateProductUseCase(ref.watch(inventoryRepositoryProvider)),
);

final Provider<RegisterStockMovementUseCase>
registerStockMovementUseCaseProvider =
Provider<RegisterStockMovementUseCase>(
      (Ref ref) =>
      RegisterStockMovementUseCase(ref.watch(inventoryRepositoryProvider)),
);

final Provider<GetLowStockProductsUseCase> getLowStockProductsUseCaseProvider =
Provider<GetLowStockProductsUseCase>(
      (Ref ref) =>
      GetLowStockProductsUseCase(ref.watch(inventoryRepositoryProvider)),
);

final Provider<GetCategoriesUseCase> getCategoriesUseCaseProvider =
Provider<GetCategoriesUseCase>(
      (Ref ref) => GetCategoriesUseCase(ref.watch(inventoryRepositoryProvider)),
);

final Provider<GetSuppliersUseCase> getSuppliersUseCaseProvider =
Provider<GetSuppliersUseCase>(
      (Ref ref) => GetSuppliersUseCase(ref.watch(inventoryRepositoryProvider)),
);

final Provider<GetMovementHistoryUseCase> getMovementHistoryUseCaseProvider =
Provider<GetMovementHistoryUseCase>(
      (Ref ref) =>
      GetMovementHistoryUseCase(ref.watch(inventoryRepositoryProvider)),
);

// --- Datos de catálogo ---

final FutureProvider<List<InventoryProduct>> inventoryProductsProvider =
FutureProvider<List<InventoryProduct>>((Ref ref) async {
  final Result<List<InventoryProduct>> result =
  await ref.watch(getInventoryProductsUseCaseProvider).call();
  return result.when(
    success: (List<InventoryProduct> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<InventoryProduct>> lowStockProductsProvider =
FutureProvider<List<InventoryProduct>>((Ref ref) async {
  final Result<List<InventoryProduct>> result =
  await ref.watch(getLowStockProductsUseCaseProvider).call();
  return result.when(
    success: (List<InventoryProduct> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<Category>> inventoryCategoriesProvider =
FutureProvider<List<Category>>((Ref ref) async {
  final Result<List<Category>> result =
  await ref.watch(getCategoriesUseCaseProvider).call();
  return result.when(
    success: (List<Category> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<Supplier>> suppliersProvider =
FutureProvider<List<Supplier>>((Ref ref) async {
  final Result<List<Supplier>> result =
  await ref.watch(getSuppliersUseCaseProvider).call();
  return result.when(
    success: (List<Supplier> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

/// Historial de movimientos, opcionalmente filtrado por producto.
final movementHistoryProvider =
FutureProvider.family<List<StockMovement>, String?>(
      (Ref ref, String? productId) async {
    final Result<List<StockMovement>> result =
    await ref.watch(getMovementHistoryUseCaseProvider).call(
      productId: productId,
    );
    return result.when(
      success: (List<StockMovement> data) => data,
      failure: (failure) => throw Exception(failure.message),
    );
  },
);
/// Bitácora de auditoría, opcionalmente filtrada por producto.
final auditLogProvider =
FutureProvider.family<List<InventoryAuditEntry>, String?>(
      (Ref ref, String? productId) async {
    final Result<List<InventoryAuditEntry>> result =
    await ref.watch(inventoryRepositoryProvider).getAuditLog(
      productId: productId,
    );
    return result.when(
      success: (List<InventoryAuditEntry> data) => data,
      failure: (failure) => throw Exception(failure.message),
    );
  },
);
// --- Controlador: formulario de producto ---

sealed class ProductFormState {
  const ProductFormState();
}

class ProductFormIdle extends ProductFormState {
  const ProductFormIdle();
}

class ProductFormSubmitting extends ProductFormState {
  const ProductFormSubmitting();
}

class ProductFormSuccess extends ProductFormState {
  const ProductFormSuccess(this.productId);
  final String productId;
}

class ProductFormError extends ProductFormState {
  const ProductFormError(this.message);
  final String message;
}

final NotifierProvider<ProductFormController, ProductFormState>
productFormControllerProvider =
NotifierProvider<ProductFormController, ProductFormState>(
  ProductFormController.new,
);

class ProductFormController extends Notifier<ProductFormState> {
  @override
  ProductFormState build() => const ProductFormIdle();

  Future<void> submit({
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
  }) async {
    state = const ProductFormSubmitting();

    final Result<String> result = await ref.read(createProductUseCaseProvider).call(
      sku: sku,
      name: name,
      unitPrice: unitPrice,
      costPrice: costPrice,
      currencyCode: currencyCode,
      unitOfMeasure: unitOfMeasure,
      reorderPoint: reorderPoint,
      categoryId: categoryId,
      supplierId: supplierId,
      initialStock: initialStock,
    );

    state = result.when(
      success: ProductFormSuccess.new,
      failure: (failure) => ProductFormError(failure.message),
    );

    if (result.isSuccess) {
      ref.invalidate(inventoryProductsProvider);
      ref.invalidate(lowStockProductsProvider);
    }
  }

  void reset() => state = const ProductFormIdle();
}

// --- Controlador: formulario de movimiento de stock ---

sealed class StockMovementFormState {
  const StockMovementFormState();
}

class StockMovementFormIdle extends StockMovementFormState {
  const StockMovementFormIdle();
}

class StockMovementFormSubmitting extends StockMovementFormState {
  const StockMovementFormSubmitting();
}

class StockMovementFormSuccess extends StockMovementFormState {
  const StockMovementFormSuccess(this.movementId);
  final String movementId;
}

class StockMovementFormError extends StockMovementFormState {
  const StockMovementFormError(this.message);
  final String message;
}

final NotifierProvider<StockMovementFormController, StockMovementFormState>
stockMovementFormControllerProvider =
NotifierProvider<StockMovementFormController, StockMovementFormState>(
  StockMovementFormController.new,
);

class StockMovementFormController extends Notifier<StockMovementFormState> {
  @override
  StockMovementFormState build() => const StockMovementFormIdle();

  Future<void> submit({
    required String productId,
    required MovementType movementType,
    required double quantity,
    double? unitCost,
    String? reference,
    String? notes,
  }) async {
    state = const StockMovementFormSubmitting();

    final Result<String> result =
    await ref.read(registerStockMovementUseCaseProvider).call(
      productId: productId,
      movementType: movementType,
      quantity: quantity,
      unitCost: unitCost,
      reference: reference,
      notes: notes,
    );

    state = result.when(
      success: StockMovementFormSuccess.new,
      failure: (failure) => StockMovementFormError(failure.message),
    );

    if (result.isSuccess) {
      ref.invalidate(inventoryProductsProvider);
      ref.invalidate(lowStockProductsProvider);
      ref.invalidate(movementHistoryProvider);
      ref.invalidate(auditLogProvider);
    }
  }

  void reset() => state = const StockMovementFormIdle();
}
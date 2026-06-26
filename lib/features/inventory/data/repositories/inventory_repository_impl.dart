import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/inventory_audit_entry.dart';
import '../../domain/entities/inventory_product.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_datasource.dart';
import '../models/inventory_product_model.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._remote);

  final InventoryRemoteDataSource _remote;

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
  Future<Result<List<Category>>> getCategories() =>
      _guard(() => _remote.getCategories());

  @override
  Future<Result<List<Supplier>>> getSuppliers() =>
      _guard(() => _remote.getSuppliers());

  @override
  Future<Result<List<InventoryProduct>>> getProducts() =>
      _guard(() => _remote.getProducts());

  @override
  Future<Result<String>> createProduct({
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
  }) {
    final InventoryProductModel draft = InventoryProductModel(
      id: '',
      sku: sku,
      name: name,
      unitPrice: unitPrice,
      costPrice: costPrice,
      currencyCode: currencyCode,
      currentStock: initialStock,
      reorderPoint: reorderPoint,
      unitOfMeasure: unitOfMeasure,
      isActive: true,
      categoryId: categoryId,
      supplierId: supplierId,
    );
    return _guard(() => _remote.createProduct(draft.toInsertJson()));
  }

  @override
  Future<Result<List<InventoryProduct>>> getLowStockProducts() =>
      _guard(() => _remote.getLowStockProducts());

  @override
  Future<Result<String>> registerStockMovement({
    required String productId,
    required MovementType movementType,
    required double quantity,
    double? unitCost,
    String? reference,
    String? notes,
  }) {
    return _guard(() => _remote.registerStockMovement(
      productId: productId,
      movementType: movementType.value,
      quantity: quantity,
      unitCost: unitCost,
      reference: reference,
      notes: notes,
    ));
  }

  @override
  Future<Result<List<StockMovement>>> getMovementHistory({
    String? productId,
    int limit = 100,
  }) {
    return _guard(
          () => _remote.getMovementHistory(productId: productId, limit: limit),
    );
  }

  @override
  Future<Result<List<InventoryAuditEntry>>> getAuditLog({String? productId}) {
    return _guard(() => _remote.getAuditLog(productId: productId));
  }
}
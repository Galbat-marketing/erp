import '../../../../core/utils/result.dart';
import '../entities/category.dart';
import '../entities/inventory_audit_entry.dart';
import '../entities/inventory_product.dart';
import '../entities/movement_type.dart';
import '../entities/stock_movement.dart';
import '../entities/supplier.dart';

abstract class InventoryRepository {
  // Catálogos
  Future<Result<List<Category>>> getCategories();
  Future<Result<List<Supplier>>> getSuppliers();

  // Productos
  Future<Result<List<InventoryProduct>>> getProducts();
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
    double initialStock,
  });
  Future<Result<List<InventoryProduct>>> getLowStockProducts();

  // Movimientos
  Future<Result<String>> registerStockMovement({
    required String productId,
    required MovementType movementType,
    required double quantity,
    double? unitCost,
    String? reference,
    String? notes,
  });
  Future<Result<List<StockMovement>>> getMovementHistory({
    String? productId,
    int limit,
  });

  // Auditoría
  Future<Result<List<InventoryAuditEntry>>> getAuditLog({String? productId});
}
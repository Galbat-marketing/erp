import '../../domain/entities/inventory_product.dart';

class InventoryProductModel extends InventoryProduct {
  const InventoryProductModel({
    required super.id,
    required super.sku,
    required super.name,
    required super.unitPrice,
    required super.costPrice,
    required super.currencyCode,
    required super.currentStock,
    required super.reorderPoint,
    required super.unitOfMeasure,
    required super.isActive,
    super.categoryId,
    super.categoryName,
    super.supplierId,
    super.supplierName,
  });

  /// Espera una fila de `products` con
  /// `*, categories(name), suppliers(name)` embebido.
  factory InventoryProductModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? categoryJson =
    json['categories'] as Map<String, dynamic>?;
    final Map<String, dynamic>? supplierJson =
    json['suppliers'] as Map<String, dynamic>?;

    return InventoryProductModel(
      id: json['id'] as String,
      sku: json['sku'] as String,
      name: json['name'] as String,
      unitPrice: (json['unit_price'] as num).toDouble(),
      costPrice: (json['cost_price'] as num).toDouble(),
      currencyCode: json['currency_code'] as String,
      currentStock: (json['current_stock'] as num).toDouble(),
      reorderPoint: (json['reorder_point'] as num).toDouble(),
      unitOfMeasure: json['unit_of_measure'] as String,
      isActive: json['is_active'] as bool,
      categoryId: json['category_id'] as String?,
      categoryName: categoryJson?['name'] as String?,
      supplierId: json['supplier_id'] as String?,
      supplierName: supplierJson?['name'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return <String, dynamic>{
      'sku': sku,
      'name': name,
      'unit_price': unitPrice,
      'cost_price': costPrice,
      'currency_code': currencyCode,
      'unit_of_measure': unitOfMeasure,
      'reorder_point': reorderPoint,
      'category_id': categoryId,
      'supplier_id': supplierId,
      'current_stock': currentStock,
    };
  }
}
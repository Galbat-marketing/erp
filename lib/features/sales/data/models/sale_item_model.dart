import '../../domain/entities/sale_item.dart';
import 'product_model.dart';

class SaleItemModel extends SaleItem {
  const SaleItemModel({
    required super.productId,
    required super.quantity,
    required super.unitPrice,
    super.product,
  });

  /// Espera una fila de `sale_items`, opcionalmente con join a `products`.
  factory SaleItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? productJson =
    json['products'] as Map<String, dynamic>?;

    return SaleItemModel(
      productId: json['product_id'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unit_price'] as num).toDouble(),
      product: productJson != null ? ProductRefModel.fromJson(productJson) : null,
    );
  }
}
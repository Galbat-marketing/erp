import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_movement.dart';

class StockMovementModel extends StockMovement {
  const StockMovementModel({
    required super.id,
    required super.productId,
    required super.movementType,
    required super.quantity,
    required super.performedBy,
    required super.createdAt,
    super.productName,
    super.performedByName,
    super.unitCost,
    super.reference,
    super.notes,
  });

  /// Espera una fila de `stock_movements` con
  /// `*, products(name), profiles(full_name)` embebido.
  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? productJson =
    json['products'] as Map<String, dynamic>?;
    final Map<String, dynamic>? profileJson =
    json['profiles'] as Map<String, dynamic>?;

    return StockMovementModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      movementType: MovementType.fromString(json['movement_type'] as String),
      quantity: (json['quantity'] as num).toDouble(),
      performedBy: json['performed_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      productName: productJson?['name'] as String?,
      performedByName: profileJson?['full_name'] as String?,
      unitCost: (json['unit_cost'] as num?)?.toDouble(),
      reference: json['reference'] as String?,
      notes: json['notes'] as String?,
    );
  }
}
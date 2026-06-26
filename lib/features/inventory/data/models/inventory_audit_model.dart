import '../../domain/entities/inventory_audit_entry.dart';
import '../../domain/entities/movement_type.dart';

class InventoryAuditEntryModel extends InventoryAuditEntry {
  const InventoryAuditEntryModel({
    required super.id,
    required super.productId,
    required super.movementType,
    required super.quantity,
    required super.previousStock,
    required super.newStock,
    required super.performedBy,
    required super.createdAt,
    super.productName,
    super.performedByName,
  });

  /// Espera una fila de `inventory_audit_log` con
  /// `*, products(name), profiles(full_name)` embebido.
  factory InventoryAuditEntryModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? productJson =
    json['products'] as Map<String, dynamic>?;
    final Map<String, dynamic>? profileJson =
    json['profiles'] as Map<String, dynamic>?;

    return InventoryAuditEntryModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      movementType: MovementType.fromString(json['movement_type'] as String),
      quantity: (json['quantity'] as num).toDouble(),
      previousStock: (json['previous_stock'] as num).toDouble(),
      newStock: (json['new_stock'] as num).toDouble(),
      performedBy: json['performed_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      productName: productJson?['name'] as String?,
      performedByName: profileJson?['full_name'] as String?,
    );
  }
}
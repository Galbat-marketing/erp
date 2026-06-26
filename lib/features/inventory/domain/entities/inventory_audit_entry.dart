import 'package:equatable/equatable.dart';

import 'movement_type.dart';

/// Entrada del historial inmutable de auditoría (snapshot antes/después
/// de cada movimiento). Nunca se inserta/edita manualmente desde la app;
/// solo lectura.
class InventoryAuditEntry extends Equatable {
  const InventoryAuditEntry({
    required this.id,
    required this.productId,
    required this.movementType,
    required this.quantity,
    required this.previousStock,
    required this.newStock,
    required this.performedBy,
    required this.createdAt,
    this.productName,
    this.performedByName,
  });

  final String id;
  final String productId;
  final MovementType movementType;
  final double quantity;
  final double previousStock;
  final double newStock;
  final String performedBy;
  final DateTime createdAt;
  final String? productName;
  final String? performedByName;

  @override
  List<Object?> get props => <Object?>[
    id,
    productId,
    movementType,
    quantity,
    previousStock,
    newStock,
    performedBy,
    createdAt,
    productName,
    performedByName,
  ];
}
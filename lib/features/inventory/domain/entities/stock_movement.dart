import 'package:equatable/equatable.dart';

import 'movement_type.dart';

class StockMovement extends Equatable {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.movementType,
    required this.quantity,
    required this.performedBy,
    required this.createdAt,
    this.productName,
    this.performedByName,
    this.unitCost,
    this.reference,
    this.notes,
  });

  final String id;
  final String productId;
  final MovementType movementType;
  final double quantity;
  final String performedBy;
  final DateTime createdAt;
  final String? productName;
  final String? performedByName;
  final double? unitCost;
  final String? reference;
  final String? notes;

  @override
  List<Object?> get props => <Object?>[
    id,
    productId,
    movementType,
    quantity,
    performedBy,
    createdAt,
    productName,
    performedByName,
    unitCost,
    reference,
    notes,
  ];
}
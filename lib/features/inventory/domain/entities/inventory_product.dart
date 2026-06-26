import 'package:equatable/equatable.dart';

class InventoryProduct extends Equatable {
  const InventoryProduct({
    required this.id,
    required this.sku,
    required this.name,
    required this.unitPrice,
    required this.costPrice,
    required this.currencyCode,
    required this.currentStock,
    required this.reorderPoint,
    required this.unitOfMeasure,
    required this.isActive,
    this.categoryId,
    this.categoryName,
    this.supplierId,
    this.supplierName,
  });

  final String id;
  final String sku;
  final String name;
  final double unitPrice;
  final double costPrice;
  final String currencyCode;
  final double currentStock;
  final double reorderPoint;
  final String unitOfMeasure;
  final bool isActive;
  final String? categoryId;
  final String? categoryName;
  final String? supplierId;
  final String? supplierName;

  bool get isLowStock => currentStock <= reorderPoint;
  bool get isService => unitOfMeasure == 'servicio';

  double get marginPerUnit => unitPrice - costPrice;

  String get displayLabel => '$sku · $name';

  @override
  List<Object?> get props => <Object?>[
    id,
    sku,
    name,
    unitPrice,
    costPrice,
    currencyCode,
    currentStock,
    reorderPoint,
    unitOfMeasure,
    isActive,
    categoryId,
    categoryName,
    supplierId,
    supplierName,
  ];
}
import 'package:equatable/equatable.dart';

/// Referencia mínima de producto para el módulo de Ventas (catálogo
/// completo con stock, categorías, etc. vive en el módulo de Inventario).
class ProductRef extends Equatable {
  const ProductRef({
    required this.id,
    required this.sku,
    required this.name,
    required this.unitPrice,
    required this.currencyCode,
    required this.isActive,
  });

  final String id;
  final String sku;
  final String name;
  final double unitPrice;
  final String currencyCode;
  final bool isActive;

  String get displayLabel => '$sku · $name';

  @override
  List<Object?> get props =>
      <Object?>[id, sku, name, unitPrice, currencyCode, isActive];
}
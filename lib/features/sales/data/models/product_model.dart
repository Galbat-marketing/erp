import '../../domain/entities/product_ref.dart';

class ProductRefModel extends ProductRef {
  const ProductRefModel({
    required super.id,
    required super.sku,
    required super.name,
    required super.unitPrice,
    required super.currencyCode,
    required super.isActive,
  });

  factory ProductRefModel.fromJson(Map<String, dynamic> json) {
    return ProductRefModel(
      id: json['id'] as String,
      sku: json['sku'] as String,
      name: json['name'] as String,
      unitPrice: (json['unit_price'] as num).toDouble(),
      currencyCode: json['currency_code'] as String,
      isActive: json['is_active'] as bool,
    );
  }
}
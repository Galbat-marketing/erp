import '../../domain/entities/sales_report.dart';

class SalesBySellerModel extends SalesBySeller {
  const SalesBySellerModel({
    required super.sellerId,
    required super.sellerName,
    required super.totalSales,
    required super.totalAmount,
  });

  factory SalesBySellerModel.fromJson(Map<String, dynamic> json) {
    return SalesBySellerModel(
      sellerId: json['seller_id'] as String,
      sellerName: json['seller_name'] as String,
      totalSales: (json['total_sales'] as num).toInt(),
      totalAmount: (json['total_amount'] as num).toDouble(),
    );
  }
}

class SalesByProductModel extends SalesByProduct {
  const SalesByProductModel({
    required super.productId,
    required super.productName,
    required super.totalQuantity,
    required super.totalAmount,
  });

  factory SalesByProductModel.fromJson(Map<String, dynamic> json) {
    return SalesByProductModel(
      productId: json['product_id'] as String,
      productName: json['product_name'] as String,
      totalQuantity: (json['total_quantity'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
    );
  }
}

class SalesTimeseriesPointModel extends SalesTimeseriesPoint {
  const SalesTimeseriesPointModel({
    required super.day,
    required super.totalAmount,
  });

  factory SalesTimeseriesPointModel.fromJson(Map<String, dynamic> json) {
    return SalesTimeseriesPointModel(
      day: DateTime.parse(json['sale_day'] as String),
      totalAmount: (json['total_amount'] as num).toDouble(),
    );
  }
}
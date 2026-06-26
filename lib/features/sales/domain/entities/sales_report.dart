import 'package:equatable/equatable.dart';

class SalesBySeller extends Equatable {
  const SalesBySeller({
    required this.sellerId,
    required this.sellerName,
    required this.totalSales,
    required this.totalAmount,
  });

  final String sellerId;
  final String sellerName;
  final int totalSales;
  final double totalAmount;

  @override
  List<Object?> get props =>
      <Object?>[sellerId, sellerName, totalSales, totalAmount];
}

class SalesByProduct extends Equatable {
  const SalesByProduct({
    required this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalAmount,
  });

  final String productId;
  final String productName;
  final double totalQuantity;
  final double totalAmount;

  @override
  List<Object?> get props =>
      <Object?>[productId, productName, totalQuantity, totalAmount];
}

class SalesTimeseriesPoint extends Equatable {
  const SalesTimeseriesPoint({
    required this.day,
    required this.totalAmount,
  });

  final DateTime day;
  final double totalAmount;

  @override
  List<Object?> get props => <Object?>[day, totalAmount];
}
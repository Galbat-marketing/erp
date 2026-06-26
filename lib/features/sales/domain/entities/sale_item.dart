import 'package:equatable/equatable.dart';

import 'product_ref.dart';

class SaleItem extends Equatable {
  const SaleItem({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    this.product,
  });

  final String productId;
  final double quantity;
  final double unitPrice;
  final ProductRef? product;

  double get lineTotal => quantity * unitPrice;

  Map<String, dynamic> toRpcJson() {
    return <String, dynamic>{
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
    };
  }

  @override
  List<Object?> get props => <Object?>[productId, quantity, unitPrice, product];
}
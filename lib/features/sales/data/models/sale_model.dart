import '../../domain/entities/payment_method.dart';
import '../../domain/entities/sale.dart';
import '../../domain/entities/sale_item.dart';
import '../../domain/entities/sale_status.dart';
import 'sale_item_model.dart';

class SaleModel extends Sale {
  const SaleModel({
    required super.id,
    required super.saleNumber,
    required super.customerId,
    required super.sellerId,
    required super.saleDate,
    required super.currencyCode,
    required super.exchangeRate,
    required super.subtotal,
    required super.taxAmount,
    required super.total,
    required super.paymentMethod,
    required super.isPaid,
    required super.status,
    required super.items,
    super.customerName,
    super.sellerName,
    super.notes,
  });

  /// Espera una fila de `sales` con
  /// `*, customers(full_name), profiles(full_name), sale_items(*, products(*))`.
  factory SaleModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems =
        (json['sale_items'] as List<dynamic>?) ?? <dynamic>[];
    final List<SaleItem> items = rawItems
        .map((dynamic i) => SaleItemModel.fromJson(i as Map<String, dynamic>))
        .toList();

    final Map<String, dynamic>? customerJson =
    json['customers'] as Map<String, dynamic>?;
    final Map<String, dynamic>? sellerJson =
    json['profiles'] as Map<String, dynamic>?;

    return SaleModel(
      id: json['id'] as String,
      saleNumber: json['sale_number'] as int,
      customerId: json['customer_id'] as String,
      sellerId: json['seller_id'] as String,
      saleDate: DateTime.parse(json['sale_date'] as String),
      currencyCode: json['currency_code'] as String,
      exchangeRate: (json['exchange_rate'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
      taxAmount: (json['tax_amount'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      paymentMethod: PaymentMethod.fromString(json['payment_method'] as String),
      isPaid: json['is_paid'] as bool,
      status: SaleStatus.fromString(json['status'] as String),
      notes: json['notes'] as String?,
      customerName: customerJson?['full_name'] as String?,
      sellerName: sellerJson?['full_name'] as String?,
      items: items,
    );
  }
}
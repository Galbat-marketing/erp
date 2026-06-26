import 'package:equatable/equatable.dart';

import 'payment_method.dart';
import 'sale_item.dart';
import 'sale_status.dart';

class Sale extends Equatable {
  const Sale({
    required this.id,
    required this.saleNumber,
    required this.customerId,
    required this.sellerId,
    required this.saleDate,
    required this.currencyCode,
    required this.exchangeRate,
    required this.subtotal,
    required this.taxAmount,
    required this.total,
    required this.paymentMethod,
    required this.isPaid,
    required this.status,
    required this.items,
    this.customerName,
    this.sellerName,
    this.notes,
  });

  final String id;
  final int saleNumber;
  final String customerId;
  final String sellerId;
  final DateTime saleDate;
  final String currencyCode;
  final double exchangeRate;
  final double subtotal;
  final double taxAmount;
  final double total;
  final PaymentMethod paymentMethod;
  final bool isPaid;
  final SaleStatus status;
  final List<SaleItem> items;
  final String? customerName;
  final String? sellerName;
  final String? notes;

  @override
  List<Object?> get props => <Object?>[
    id,
    saleNumber,
    customerId,
    sellerId,
    saleDate,
    currencyCode,
    exchangeRate,
    subtotal,
    taxAmount,
    total,
    paymentMethod,
    isPaid,
    status,
    items,
    customerName,
    sellerName,
    notes,
  ];
}
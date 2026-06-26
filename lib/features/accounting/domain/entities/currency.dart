import 'package:equatable/equatable.dart';

class Currency extends Equatable {
  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.isBase,
    required this.decimalPlaces,
    required this.isActive,
  });

  final String code;
  final String name;
  final String symbol;
  final bool isBase;
  final int decimalPlaces;
  final bool isActive;

  String format(double amount) {
    return '$symbol${amount.toStringAsFixed(decimalPlaces)}';
  }

  @override
  List<Object?> get props =>
      <Object?>[code, name, symbol, isBase, decimalPlaces, isActive];
}
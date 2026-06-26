import 'package:equatable/equatable.dart';

/// Tasa de conversión de [currencyCode] hacia la moneda base, vigente
/// desde [effectiveDate]. Ej: 1 EUR = 1.08 USD -> rateToBase = 1.08.
class ExchangeRate extends Equatable {
  const ExchangeRate({
    required this.id,
    required this.currencyCode,
    required this.rateToBase,
    required this.effectiveDate,
  });

  final String id;
  final String currencyCode;
  final double rateToBase;
  final DateTime effectiveDate;

  double convertToBase(double amount) => amount * rateToBase;

  double convertFromBase(double amountInBase) => amountInBase / rateToBase;

  @override
  List<Object?> get props =>
      <Object?>[id, currencyCode, rateToBase, effectiveDate];
}
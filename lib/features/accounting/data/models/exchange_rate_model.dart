import '../../domain/entities/exchange_rate.dart';

class ExchangeRateModel extends ExchangeRate {
  const ExchangeRateModel({
    required super.id,
    required super.currencyCode,
    required super.rateToBase,
    required super.effectiveDate,
  });

  factory ExchangeRateModel.fromJson(Map<String, dynamic> json) {
    return ExchangeRateModel(
      id: json['id'] as String,
      currencyCode: json['currency_code'] as String,
      rateToBase: (json['rate_to_base'] as num).toDouble(),
      effectiveDate: DateTime.parse(json['effective_date'] as String),
    );
  }
}
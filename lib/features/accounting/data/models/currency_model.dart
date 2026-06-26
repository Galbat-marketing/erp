import '../../domain/entities/currency.dart';

class CurrencyModel extends Currency {
  const CurrencyModel({
    required super.code,
    required super.name,
    required super.symbol,
    required super.isBase,
    required super.decimalPlaces,
    required super.isActive,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      code: json['code'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      isBase: json['is_base'] as bool,
      decimalPlaces: json['decimal_places'] as int,
      isActive: json['is_active'] as bool,
    );
  }
}
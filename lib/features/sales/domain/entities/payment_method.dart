/// Métodos de pago MANUALES. No hay integración de pasarela todavía.
enum PaymentMethod {
  efectivo('efectivo'),
  transferencia('transferencia'),
  tarjetaManual('tarjeta_manual'),
  otro('otro');

  const PaymentMethod(this.value);

  final String value;

  static PaymentMethod fromString(String raw) {
    return PaymentMethod.values.firstWhere(
          (PaymentMethod m) => m.value == raw,
      orElse: () => PaymentMethod.otro,
    );
  }

  String get displayName {
    switch (this) {
      case PaymentMethod.efectivo:
        return 'Efectivo';
      case PaymentMethod.transferencia:
        return 'Transferencia';
      case PaymentMethod.tarjetaManual:
        return 'Tarjeta (registro manual)';
      case PaymentMethod.otro:
        return 'Otro';
    }
  }
}
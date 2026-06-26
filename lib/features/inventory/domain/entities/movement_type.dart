/// Tipo de movimiento de inventario. El valor `value` debe coincidir
/// EXACTAMENTE con el enum `movement_type` de Postgres.
enum MovementType {
  entrada('entrada'),
  salida('salida'),
  ajustePositivo('ajuste_positivo'),
  ajusteNegativo('ajuste_negativo'),
  venta('venta'),
  devolucion('devolucion');

  const MovementType(this.value);

  final String value;

  static MovementType fromString(String raw) {
    return MovementType.values.firstWhere(
          (MovementType t) => t.value == raw,
      orElse: () => MovementType.ajustePositivo,
    );
  }

  String get displayName {
    switch (this) {
      case MovementType.entrada:
        return 'Entrada';
      case MovementType.salida:
        return 'Salida';
      case MovementType.ajustePositivo:
        return 'Ajuste (+)';
      case MovementType.ajusteNegativo:
        return 'Ajuste (-)';
      case MovementType.venta:
        return 'Venta';
      case MovementType.devolucion:
        return 'Devolución';
    }
  }

  /// Movimientos que incrementan el stock vs. los que lo reducen.
  bool get increasesStock =>
      this == MovementType.entrada ||
          this == MovementType.ajustePositivo ||
          this == MovementType.devolucion;
}
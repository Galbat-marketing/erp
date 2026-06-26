enum SaleStatus {
  borrador('borrador'),
  confirmada('confirmada'),
  anulada('anulada');

  const SaleStatus(this.value);

  final String value;

  static SaleStatus fromString(String raw) {
    return SaleStatus.values.firstWhere(
          (SaleStatus s) => s.value == raw,
      orElse: () => SaleStatus.confirmada,
    );
  }

  String get displayName {
    switch (this) {
      case SaleStatus.borrador:
        return 'Borrador';
      case SaleStatus.confirmada:
        return 'Confirmada';
      case SaleStatus.anulada:
        return 'Anulada';
    }
  }
}
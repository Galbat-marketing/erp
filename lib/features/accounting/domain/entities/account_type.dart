/// Tipos del plan de cuentas. El valor `value` debe coincidir EXACTAMENTE
/// con el enum `account_type` de Postgres.
enum AccountType {
  activo('activo'),
  pasivo('pasivo'),
  patrimonio('patrimonio'),
  ingreso('ingreso'),
  gasto('gasto');

  const AccountType(this.value);

  final String value;

  static AccountType fromString(String raw) {
    return AccountType.values.firstWhere(
          (AccountType t) => t.value == raw,
      orElse: () => AccountType.gasto,
    );
  }

  String get displayName {
    switch (this) {
      case AccountType.activo:
        return 'Activo';
      case AccountType.pasivo:
        return 'Pasivo';
      case AccountType.patrimonio:
        return 'Patrimonio';
      case AccountType.ingreso:
        return 'Ingreso';
      case AccountType.gasto:
        return 'Gasto';
    }
  }

  /// En partida doble: activo y gasto aumentan por débito;
  /// pasivo, patrimonio e ingreso aumentan por crédito.
  bool get increasesWithDebit =>
      this == AccountType.activo || this == AccountType.gasto;
}
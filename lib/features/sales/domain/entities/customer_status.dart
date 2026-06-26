enum CustomerStatus {
  prospecto('prospecto'),
  activo('activo'),
  inactivo('inactivo');

  const CustomerStatus(this.value);

  final String value;

  static CustomerStatus fromString(String raw) {
    return CustomerStatus.values.firstWhere(
          (CustomerStatus s) => s.value == raw,
      orElse: () => CustomerStatus.prospecto,
    );
  }

  String get displayName {
    switch (this) {
      case CustomerStatus.prospecto:
        return 'Prospecto';
      case CustomerStatus.activo:
        return 'Activo';
      case CustomerStatus.inactivo:
        return 'Inactivo';
    }
  }
}
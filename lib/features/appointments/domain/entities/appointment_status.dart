/// Estado de una cita. El valor `value` debe coincidir EXACTAMENTE con
/// el enum `appointment_status` de Postgres.
enum AppointmentStatus {
  programada('programada'),
  confirmada('confirmada'),
  completada('completada'),
  cancelada('cancelada'),
  noAsistio('no_asistio');

  const AppointmentStatus(this.value);

  final String value;

  static AppointmentStatus fromString(String raw) {
    return AppointmentStatus.values.firstWhere(
          (AppointmentStatus s) => s.value == raw,
      orElse: () => AppointmentStatus.programada,
    );
  }

  String get displayName {
    switch (this) {
      case AppointmentStatus.programada:
        return 'Programada';
      case AppointmentStatus.confirmada:
        return 'Confirmada';
      case AppointmentStatus.completada:
        return 'Completada';
      case AppointmentStatus.cancelada:
        return 'Cancelada';
      case AppointmentStatus.noAsistio:
        return 'No asistió';
    }
  }

  bool get isActive =>
      this == AppointmentStatus.programada || this == AppointmentStatus.confirmada;
}
import 'dart:async';

import '../../features/appointments/domain/entities/appointment.dart';
import '../utils/logger.dart';

/// Alternativa de recordatorio para plataformas sin soporte FCM
/// (Windows/Linux desktop): hace polling local de citas próximas
/// mientras la app está abierta y dispara un callback visual
/// (ej. mostrar un `SnackBar` o diálogo) en vez de una push real.
///
/// Esto NO sustituye a FCM (no funciona con la app cerrada), pero
/// cubre el caso de uso de "tengo la app de escritorio abierta y
/// quiero ver el aviso igual".
class NotificationScheduler {
  NotificationScheduler({
    required this.onReminderDue,
    this.checkInterval = const Duration(minutes: 1),
  });

  final void Function(Appointment appointment) onReminderDue;
  final Duration checkInterval;

  Timer? _timer;
  final Set<String> _alreadyNotified = <String>{};

  void start(List<Appointment> Function() getUpcomingAppointments) {
    _timer?.cancel();
    _timer = Timer.periodic(checkInterval, (_) {
      final DateTime now = DateTime.now();
      for (final Appointment appt in getUpcomingAppointments()) {
        if (_alreadyNotified.contains(appt.id)) continue;
        final DateTime reminderTime = appt.startTime.subtract(
          Duration(minutes: appt.reminderMinutesBefore),
        );
        if (!now.isBefore(reminderTime) && now.isBefore(appt.startTime)) {
          _alreadyNotified.add(appt.id);
          onReminderDue(appt);
        }
      }
    });
    appLogger.i('NotificationScheduler local iniciado (polling cada $checkInterval).');
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
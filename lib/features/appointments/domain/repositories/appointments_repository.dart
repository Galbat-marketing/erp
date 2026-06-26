import '../../../../core/utils/result.dart';
import '../entities/appointment.dart';
import '../entities/appointment_status.dart';

abstract class AppointmentsRepository {
  Future<Result<List<Appointment>>> getAppointmentsInRange({
    required DateTime start,
    required DateTime end,
  });

  Future<Result<Appointment>> getAppointmentById(String id);

  Future<Result<String>> createAppointment({
    required String title,
    required String assignedTo,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? customerId,
    String? location,
    int reminderMinutesBefore,
  });

  Future<Result<void>> updateAppointment({
    required String id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    String? location,
    AppointmentStatus? status,
    int? reminderMinutesBefore,
  });

  Future<Result<void>> cancelAppointment(String id);

  // FCM
  Future<Result<void>> registerFcmToken({
    required String token,
    required String platform,
  });
}
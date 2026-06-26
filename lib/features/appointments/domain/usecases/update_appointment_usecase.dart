import '../../../../core/utils/result.dart';
import '../entities/appointment_status.dart';
import '../repositories/appointments_repository.dart';

class UpdateAppointmentUseCase {
  const UpdateAppointmentUseCase(this._repository);

  final AppointmentsRepository _repository;

  Future<Result<void>> call({
    required String id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    String? location,
    AppointmentStatus? status,
    int? reminderMinutesBefore,
  }) {
    return _repository.updateAppointment(
      id: id,
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
      location: location,
      status: status,
      reminderMinutesBefore: reminderMinutesBefore,
    );
  }
}
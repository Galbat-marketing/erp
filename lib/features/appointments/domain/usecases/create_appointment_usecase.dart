import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/appointments_repository.dart';

class CreateAppointmentUseCase {
  const CreateAppointmentUseCase(this._repository);

  final AppointmentsRepository _repository;

  Future<Result<String>> call({
    required String title,
    required String assignedTo,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? customerId,
    String? location,
    int reminderMinutesBefore = 60,
  }) {
    if (title.trim().isEmpty) {
      return Future<Result<String>>.value(
        const Error<String>(ValidationFailure('El título de la cita es obligatorio.')),
      );
    }
    if (!endTime.isAfter(startTime)) {
      return Future<Result<String>>.value(
        const Error<String>(
          ValidationFailure('La hora de fin debe ser posterior a la hora de inicio.'),
        ),
      );
    }

    return _repository.createAppointment(
      title: title.trim(),
      assignedTo: assignedTo,
      startTime: startTime,
      endTime: endTime,
      description: description,
      customerId: customerId,
      location: location,
      reminderMinutesBefore: reminderMinutesBefore,
    );
  }
}
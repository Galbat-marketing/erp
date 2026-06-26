import '../../../../core/utils/result.dart';
import '../entities/appointment.dart';
import '../repositories/appointments_repository.dart';

/// Obtiene una cita puntual por id (para la pantalla de detalle).
class GetAppointmentUseCase {
  const GetAppointmentUseCase(this._repository);

  final AppointmentsRepository _repository;

  Future<Result<Appointment>> call(String id) =>
      _repository.getAppointmentById(id);
}
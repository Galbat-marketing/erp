import '../../../../core/utils/result.dart';
import '../repositories/appointments_repository.dart';

class CancelAppointmentUseCase {
  const CancelAppointmentUseCase(this._repository);

  final AppointmentsRepository _repository;

  Future<Result<void>> call(String id) => _repository.cancelAppointment(id);
}
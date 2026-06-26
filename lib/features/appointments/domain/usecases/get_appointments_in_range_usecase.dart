import '../../../../core/utils/result.dart';
import '../entities/appointment.dart';
import '../repositories/appointments_repository.dart';

class GetAppointmentsInRangeUseCase {
  const GetAppointmentsInRangeUseCase(this._repository);

  final AppointmentsRepository _repository;

  Future<Result<List<Appointment>>> call({
    required DateTime start,
    required DateTime end,
  }) {
    return _repository.getAppointmentsInRange(start: start, end: end);
  }
}